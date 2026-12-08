#!/usr/bin/env bash
set -Eeu

apt-get install --yes \
    build-essential \
    automake

# Prints the version the given command reports, failing the build when the
# command prints no version, so /versions.json never records an empty one.
version_of()
{
  local -r name="${1}"
  local -r version="${2}"
  if [ -z "${version}" ]; then
    echo "Could not read the ${name} version" >&2
    exit 1
  fi
  echo "${version}"
}

# The installed tools are asked for their versions, so the record is what a
# dependant image builds on. A change here is what propagates this image to
# its dependants on a scheduled rebuild. Each is assigned before it is made
# readonly, because readonly would hide a failed $(...) from set -e.
source /etc/os-release
UBUNTU_VERSION=$(version_of Ubuntu "$(echo "${VERSION}" | cut --delimiter=' ' --fields=1)")
GCC_VERSION=$(version_of gcc "$(gcc -dumpfullversion)")
GPP_VERSION=$(version_of g++ "$(g++ -dumpfullversion)")
MAKE_VERSION=$(version_of make "$(make --version | sed -n 's/^GNU Make \([0-9.]*\)$/\1/p')")
AUTOMAKE_VERSION=$(version_of automake "$(automake --version | sed -n 's/^automake (GNU automake) \([0-9.]*\)$/\1/p')")
readonly UBUNTU_VERSION GCC_VERSION GPP_VERSION MAKE_VERSION AUTOMAKE_VERSION

cat > /versions.json <<EOF
{
  "os": {
    "name": "Ubuntu",
    "version": "${UBUNTU_VERSION}"
  },
  "tools": [
    {"name": "gcc", "version": "${GCC_VERSION}"},
    {"name": "g++", "version": "${GPP_VERSION}"},
    {"name": "make", "version": "${MAKE_VERSION}"},
    {"name": "automake", "version": "${AUTOMAKE_VERSION}"}
  ],
  "test_frameworks": []
}
EOF
cat /versions.json
