#!/bin/bash
set -euo pipefail
phase=$1
unit=$2
if [[ $phase == setup ]]; then
    bash tools/stage-component.sh "$unit" production
    if [[ $unit == rptadv-samplerate-adapter ]]; then
        docker pull ghcr.io/cpeter1207/rptadv-samplerate-adapter-ci:latest
        docker tag ghcr.io/cpeter1207/rptadv-samplerate-adapter-ci:latest dsp-quality:local
    else
        docker build --pull -t dsp-quality:local -f production/containers/quality.Dockerfile production/containers
    fi
    printf 'image=dsp-quality:local\ncheckout=production\n' >> "$GITHUB_OUTPUT"
    exit
fi
export RPTADV_CONTAINER_PULL=0 RPTADV_CONTAINER_DOCKER_SOCKET=0
if [[ $phase == native && ( $unit == rptadv-rnnoise-adapter || $unit == rptadv-samplerate-adapter ) ]]; then
    export RPTADV_CONTAINER_DOCKER_SOCKET=1
fi
bash workflow-tools/tools/run-in-quality-container.sh "$CACHED_QUALITY_IMAGE" "$PWD/production" bash -ec '
    git config --global --add safe.directory /workspace
    if [[ $1 == quality ]]; then exec make -j3 quality; fi
    test "$(dpkg --print-architecture)" = "$2"
    make platform-verify QUALITY_IMAGE="$3"
    if [[ $2 == amd64 ]]; then make coverage; fi
    if [[ $4 == rptadv-rnnoise-adapter ]]; then
        cp /opt/rptadv-rnnoise-debs/{librnnoise0_,librnnoise-dev_}*.deb build/debian-source/
    fi
' bash "$phase" "$3" "$CACHED_QUALITY_IMAGE" "$unit"
if [[ $phase == native ]]; then
    mkdir qualified
    cp production/build/debian-source/*.deb qualified/
    if [[ $3 == amd64 ]]; then
        sources=(production/build/*.tar.gz)
        test "${#sources[@]}" = 1
        cp "${sources[0]}" qualified/
    fi
fi
