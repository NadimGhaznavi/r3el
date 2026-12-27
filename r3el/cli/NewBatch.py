"""Ask the running R3el server to scan and process one new batch."""

import argparse
import sys

import zmq

from r3el.constants.DMessage import DMessage
from r3el.constants.DR3el import DR3el
from r3el.interface.BatchConfiguration import BatchConfiguration
from r3el.interface.BatchControl import BatchControl
from r3el.interface.Network import Network


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog='new-batch', description=__doc__,
        epilog='Processing runs in the background and can move files. Check Control or the event log for results.')
    parser.add_argument('--input-directory', default=DR3el.FILM_DIR,
                        help='incoming directory on the server (default: %(default)s)')
    parser.add_argument('--output-directory', default=DR3el.MEDIA_DIR,
                        help='media destination on the server (default: %(default)s)')
    parser.add_argument('--batch-size', type=int, default=DR3el.BATCH_SIZE,
                        help='maximum number of files and matched directories (default: %(default)s)')
    parser.add_argument('--zmq-endpoint', help='override the configured backend endpoint')
    args = vars(parser.parse_args(argv))
    endpoint = args.pop('zmq_endpoint')
    try:
        request = BatchConfiguration.resolve(args)
    except ValueError as error:
        parser.error(str(error))

    if endpoint is None:
        try:
            endpoint = Network.endpoint('backend', destination=True)
        except (OSError, ValueError) as error:
            print(f'Cannot load R3el network configuration: {error}', file=sys.stderr)
            return 1

    try:
        reply = BatchControl(endpoint).new_batch(request)
    except (zmq.ZMQError, ValueError, KeyError, TypeError) as error:
        print(f'Could not confirm batch acceptance at {endpoint} ({error}). '
              'Check Control or the event log before retrying.', file=sys.stderr)
        return 1
    match reply:
        case {'status': DMessage.ACCEPTED}:
            print(f'New batch accepted for {request.input_directory}. Follow progress in Control or the event log.')
            return 0
        case {'status': DMessage.BUSY}:
            message = 'R3el is busy. No batch was queued.'
        case {'status': DMessage.ERROR, 'error': {'code': DMessage.NOT_CONFIGURED}}:
            message = 'Start the R3el server with a model URL and without --run-batch.'
        case {'status': DMessage.ERROR, 'error': {'code': str(code)} as details}:
            message = f"Batch request failed: {details.get('message') or code}"
        case _:
            message = 'Unexpected reply. Check Control or the event log before retrying.'
    print(message, file=sys.stderr)
    return 1


if __name__ == '__main__':
    sys.exit(main())
