#!/bin/bash
set -e
export THEOS=${THEOS:-$HOME/theos}
export PATH=$THEOS/bin:$PATH
make clean
make package FINALPACKAGE=1
echo "-> packages/$(ls packages | tail -1)"
