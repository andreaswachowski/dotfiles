#!/usr/bin/env python3
# Set a Maildir file's mtime to the time the message actually arrived, taken
# from the top-most Received: header (falling back to Date:).
#
# The Maildir format has nowhere to record an arrival time, so mbsync uses the
# file's mtime: it stamps the file with the IMAP INTERNALDATE on download, and
# sends the mtime as the APPEND date on upload (both only with
# "CopyArrivalDate yes"). Deriving the mtime from the headers instead of
# inheriting it makes the uploaded copy's INTERNALDATE correct regardless of
# when the file happened to be downloaded or copied.
#
# Usage: set-arrival-mtime.py [-n|--dry-run] FILE|DIR...
#
# Directories are searched recursively for Maildir messages (cur/ and new/).

import argparse
import email
import email.policy
import email.utils
import os
import sys
import time
from pathlib import Path

# Deliberately duplicated in fix-archive-dates.py: both are standalone scripts
# in ~/bin, and a shared module would make either one harder to copy around.
HEADER_BYTES = 64 * 1024
TOLERANCE = 2  # seconds; below this a rewrite is pointless
FUTURE_SLACK = 86400  # tolerate a day of clock skew before calling a date bogus


def parse_date(value: str) -> float | None:
    try:
        return email.utils.parsedate_to_datetime(value).timestamp()
    except (TypeError, ValueError, OverflowError):
        return None


def arrival_epoch(path: Path, now: float) -> tuple[float | None, str]:
    """Return (epoch, source) for when the message arrived at the server.

    The top-most Received: header is the delivering hop, which is what the
    server stamped as INTERNALDATE. Date: is the sender's clock, used only as a
    fallback. Timestamps in the future are discarded rather than clamped: a
    clamped value would differ on every run, rewriting the file each time.
    """
    with path.open("rb") as handle:
        blob = handle.read(HEADER_BYTES)
    headers = blob.split(b"\r\n\r\n", 1)[0].split(b"\n\n", 1)[0]
    msg = email.message_from_bytes(headers, policy=email.policy.default)

    candidates: list[tuple[float | None, str]] = []
    received = msg.get_all("Received")
    if received:
        parts = str(received[0]).rsplit(";", 1)
        if len(parts) == 2:
            candidates.append((parse_date(parts[1].strip()), "Received"))
    if msg["Date"]:
        candidates.append((parse_date(str(msg["Date"])), "Date"))

    for epoch, source in candidates:
        if epoch is not None and epoch <= now + FUTURE_SLACK:
            return epoch, source
    if any(epoch is not None for epoch, _ in candidates):
        return None, "future"
    return None, "none"


def iter_messages(targets: list[str]) -> list[Path]:
    """Expand files and Maildir directories into a list of message files."""
    files: list[Path] = []
    for target in targets:
        path = Path(target)
        if path.is_dir():
            for sub in ("cur", "new"):
                box = path / sub
                if box.is_dir():
                    files.extend(sorted(p for p in box.iterdir() if p.is_file()))
            if not any((path / sub).is_dir() for sub in ("cur", "new")):
                files.extend(sorted(p for p in path.rglob("*") if p.is_file()))
        elif path.is_file():
            files.append(path)
        else:
            print(f"WARN: no such file or directory: {target}", file=sys.stderr)
    return files


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Set Maildir file mtimes to the message's arrival time."
    )
    parser.add_argument("targets", nargs="+", metavar="FILE|DIR")
    parser.add_argument(
        "-n", "--dry-run", action="store_true", help="report changes without making them"
    )
    parser.add_argument("-q", "--quiet", action="store_true", help="only report problems")
    args = parser.parse_args()

    now = time.time()
    changed = skipped = failed = 0
    for path in iter_messages(args.targets):
        try:
            epoch, source = arrival_epoch(path, now)
            current = path.stat().st_mtime
        except OSError as err:
            # One bad file must not abort a whole archive batch.
            print(f"WARN: cannot read {path}: {err}", file=sys.stderr)
            failed += 1
            continue
        if epoch is None:
            reason = "only future-dated headers" if source == "future" else "no usable date header"
            print(f"WARN: {reason}, leaving mtime alone: {path}", file=sys.stderr)
            failed += 1
            continue
        if abs(current - epoch) <= TOLERANCE:
            skipped += 1
            continue
        if not args.quiet:
            delta = (current - epoch) / 86400
            print(
                f"{'would set' if args.dry_run else 'set'} "
                f"{time.strftime('%Y-%m-%d %H:%M', time.localtime(epoch))} "
                f"({source}, was off by {delta:+.1f} d)  {path.name}"
            )
        if not args.dry_run:
            os.utime(path, (epoch, epoch))
        changed += 1

    verb = "would change" if args.dry_run else "changed"
    print(f"{verb} {changed}, already correct {skipped}, undatable {failed}")
    # Only a total failure is an error: individual undatable messages have
    # already been reported on stderr and keep whatever mtime they had.
    return 1 if failed and not (changed or skipped) else 0


if __name__ == "__main__":
    sys.exit(main())
