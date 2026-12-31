#!/bin/bash
D="/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/data"
echo "### dirs"
ls -1 "$D" 2>&1
echo "### python"
which python3; python3 -V 2>&1
echo "### probe"
python3 -I /mnt/c/Users/akclark/probe.py "$D" 2>&1
echo "### done"