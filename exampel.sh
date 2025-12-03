#!/bin/bash
transmit_png() {
	data=$(base64 "$1")
	data="${data//[[:space:]]/}"
	echo $data
	builtin local pos=0
	builtin local chunk_size=4096
	while [ $pos -lt ${#data} ]; do
		builtin echo "\e_G"
		[ $pos = "0" ] && echo "a=T,f=100,"
		builtin local chunk="${data:$pos:$chunk_size}"
		pos=$(($pos + $chunk_size))
		[ $pos -lt ${#data} ] && builtin echo "m=1"
		[ ${#chunk} -gt 0 ] && builtin echo ";%s" "${chunk}"
		builtin echo "\e\\"
	done
}

transmit_png "$1"
