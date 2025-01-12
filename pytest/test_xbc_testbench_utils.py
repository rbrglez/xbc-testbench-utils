import sys
import os

import pytest

from fusesoc.main import parse_args
from fusesoc.main import fusesoc

@pytest.mark.parametrize("test_case", ["default", "tb_check_sl", "tb_check_slv"])
def test_testbench_utils(test_case):
	FUSESOC_CONF_PATH = os.getenv('FUSESOC_CONF')

	if not FUSESOC_CONF_PATH:
		pytest.exit("FUSESOC_CONF environment variable is not set or is empty.", returncode=1)

	cmd = f"\
		fusesoc \
		--config {FUSESOC_CONF_PATH} \
		run \
			--target sim \
			testbench_utils \
			--G_TEST_CASE {test_case}"

	sys.argv = cmd.split()
	
		
	args = parse_args(sys.argv[1:])
		
	fusesoc(args)
