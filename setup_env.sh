#!/usb/bin/env bash

if [[ ! -f "fusesoc.conf" ]]; then
	fusesoc library add xbc-testbench .
fi

export FUSESOC_CONF=$(pwd)/fusesoc.conf
