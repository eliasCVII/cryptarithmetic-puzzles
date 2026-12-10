#!/bin/bash

if [ "$#" -ne 2 ]; then
    echo "Uso: bash energia.sh ./solver puzzles.txt"
    exit 1
fi

for repeticion in 1 2 3 4 5 6 7
do
    echo "Repeticion $repeticion"
    sudo perf stat -a -e power/energy-pkg/ -- "$1" "$2" > /dev/null || exit 1
done
