#!/bin/sh
# Opt out of telemetry and the self-updater unless the user decided otherwise.
# Set DO_NOT_TRACK=0 to re-enable them.
: "${DO_NOT_TRACK:=1}"
export DO_NOT_TRACK
exec /usr/libexec/0security/0security "$@"
