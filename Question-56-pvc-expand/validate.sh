#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
NS=exercise-56; banner "채점: 랩 56"
read -r PU OU < /root/.cka-lab/q56-uids 2>/dev/null
eq "StorageClass manual-expand allows volume expansion" "$(jp '{.allowVolumeExpansion}' storageclass manual-expand)" true
eq "data-pvc requests 150Mi" "$(jp '{.spec.resources.requests.storage}' pvc data-pvc -n $NS)" 150Mi
eq "data-pvc is Bound" "$(jp '{.status.phase}' pvc data-pvc -n $NS)" Bound
eq "data-pvc was not recreated" "$(jp '{.metadata.uid}' pvc data-pvc -n $NS)" "$PU"
eq "Pod app was not recreated" "$(jp '{.metadata.uid}' pod app -n $NS)" "$OU"
eq "Pod app Running" "$(jp '{.status.phase}' pod app -n $NS)" Running
summary
