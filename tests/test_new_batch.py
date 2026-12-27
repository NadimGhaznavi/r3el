"""Check the command-line trigger against the same listener used by Control."""

from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import Mock, patch

import zmq

from r3el.app.BatchControlHandler import BatchControlHandler
from r3el.cli.NewBatch import main
from r3el.constants.DR3el import DR3el
from r3el.entity.BatchRequest import BatchRequest
from r3el.interface.BatchControl import BatchControl
from r3el.interface.Network import Network
from r3el.zmq.ZMQServer import ZMQServer


class NewBatchTests(unittest.TestCase):
    def test_defaults_and_overrides_reach_the_listener_once_each(self):
        submit = Mock(side_effect=[True, False])
        handler = BatchControlHandler(submit, configured=True)
        with TemporaryDirectory() as directory, ZMQServer(
                'ipc://' + str(Path(directory) / 'batch.sock'), handler.handle) as server:
            with patch.object(Network, 'endpoint', return_value=server.endpoint) as endpoint, \
                    redirect_stdout(StringIO()) as output:
                self.assertEqual(main([]), 0)
                endpoint.assert_called_once_with('backend', destination=True)
                self.assertIn('accepted', output.getvalue())
                submit.assert_called_once_with(BatchRequest(DR3el.FILM_DIR, DR3el.MEDIA_DIR, DR3el.BATCH_SIZE))
            with redirect_stderr(StringIO()) as errors:
                self.assertEqual(main(['--zmq-endpoint', server.endpoint, '--input-directory', '/new films',
                                       '--output-directory', '/movies', '--batch-size', '17']), 1)
                self.assertIn('busy', errors.getvalue())
                submit.assert_called_with(BatchRequest('/new films', '/movies', 17))
                self.assertEqual(submit.call_count, 2)

    @patch.object(BatchControl, 'new_batch')
    def test_invalid_input_never_reaches_server(self, send):
        for args in (['--input-directory', 'relative'], ['--output-directory', ''],
                     ['--batch-size', '0'], ['--batch-size', '2.5'],
                     ['--batch-size', str(DR3el.MAX_BATCH_SIZE + 1)]):
            with self.subTest(args=args), redirect_stderr(StringIO()), self.assertRaises(SystemExit) as error:
                main(args)
            self.assertEqual(error.exception.code, 2)
        send.assert_not_called()

    @patch.object(BatchControl, 'new_batch')
    def test_configuration_error_never_sends(self, send):
        with patch.object(Network, 'endpoint', side_effect=ValueError('invalid port')), \
                redirect_stderr(StringIO()) as errors:
            self.assertEqual(main([]), 1)
        self.assertIn('invalid port', errors.getvalue())
        send.assert_not_called()

    def test_rejections_and_uncertain_outcomes_are_never_retried(self):
        for reply, detail in (
                ({'status': 'error', 'error': {'code': 'not_configured'}}, 'model URL'),
                ({'status': 'error', 'error': {'code': 'invalid_parameters', 'message': 'bad size'}}, 'bad size'),
                ({}, 'before retrying'), (zmq.Again(), 'before retrying')):
            with self.subTest(reply=reply), patch.object(BatchControl, 'new_batch', side_effect=[reply]) as send, \
                    redirect_stderr(StringIO()) as errors:
                self.assertEqual(main(['--zmq-endpoint', 'ipc:///unused']), 1)
                self.assertIn(detail, errors.getvalue())
                send.assert_called_once()

    def test_installed_command_works_from_another_directory(self):
        root = Path(__file__).resolve().parents[1]
        for installer in ('install-cli.sh', 'install-services.sh'):
            with self.subTest(installer=installer), TemporaryDirectory() as directory:
                stage = Path(directory) / 'installed'
                script = (root / 'scripts' / installer).read_text()
                modules = re.search(r'modules=\((.*?)\n\)', script, re.S).group(1).split()
                for module in modules:
                    target = stage / 'r3el' / module
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(root / 'r3el' / module, target)
                (stage / '.venv/bin').mkdir(parents=True)
                (stage / '.venv/bin/python').symlink_to(sys.executable)
                (stage / 'bin').mkdir()
                command = stage / 'bin/new-batch'
                shutil.copy(root / 'scripts/new-batch', command)
                result = subprocess.run([command, '--help'], cwd=directory, capture_output=True,
                                        text=True, check=True)
                self.assertIn('--input-directory', result.stdout)
