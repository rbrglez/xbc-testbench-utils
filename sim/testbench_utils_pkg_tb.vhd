----------------------------------------------------------------------------------------------------
-- @brief Testbench Utility Testbench Package Test
--
-- @author Rene Brglez <rene.brglez@gmail.com>
--
-- @license
-- This project is licensed under the MIT License.
-- See the LICENSE file in the root of this repository for full details.
----------------------------------------------------------------------------------------------------

library std;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library xbc;
context xbc.xbc_testbench_context;

entity testbench_utils_pkg_tb is
	generic (
		G_TEST_CASE : string := "default" -- "default | tb_check_sl | tb_check_slv"
	);
end entity;

architecture tb of testbench_utils_pkg_tb is

	constant C_CLK_PERIOD : time := 10 ns;

	signal clk : std_logic;
	signal rst : std_logic;

	----------------------------------------------------------------------------
	-- tb_check_sl
	----------------------------------------------------------------------------
	constant C_ALL_SL_VAL : std_logic_vector(8 - 1 downto 0) := "UX01ZWLH";
	signal sig_sl         : std_logic;

	----------------------------------------------------------------------------
	-- tb_check_slv
	----------------------------------------------------------------------------
	signal sig_slv_8 : std_logic_vector(8 - 1 downto 0);
	type slv_8_array_t is array (natural range <>) of std_logic_vector(8 - 1 downto 0);
	constant C_SLV_8_TEST_VECTORS : slv_8_array_t := (
			x"00", x"FF", x"4D", x"3C", x"92", x"9F", x"12", x"B8", x"AE", x"56",
			x"71", x"D4", x"F3", x"8C", x"24", x"7E", x"64", x"1D", x"E3", x"19"
		);

begin

	----------------------------------------------------------------------------
	-- Clocking
	----------------------------------------------------------------------------
	tb_clock(clk, C_CLK_PERIOD);

	----------------------------------------------------------------------------
	-- Main
	----------------------------------------------------------------------------
	main : process
		variable start      : time;
		variable clk_cycles : integer;
		variable errs       : integer;
		variable vector_len : integer := C_SLV_8_TEST_VECTORS'length;

		variable short_div : integer := 60;
	begin

		------------------------------------------------------------------------
		-- default
		------------------------------------------------------------------------
		if (G_TEST_CASE = "default") then
			banner("Starting G_TEST_CASE:" & G_TEST_CASE);

			--------------------------------------------------------------------
			errs := error_cnt.get;
			print(divider(short_div));
			log_info("Start Testing procedures 'tb_clk_period'");
			for i in 0 to 10 loop
				start := now;
				tb_clk_period(clk, i);

				clk_cycles := (now - start) / C_CLK_PERIOD;
				tb_check(clk_cycles, i, "Received unexepected number of clock cycles", debug => false);
				tb_check(now - start, i * C_CLK_PERIOD, "Received unexpected time", debug    => false);
			end loop;
			log_info("Stop Testing procedures 'tb_clk_period'");
			log_info("Number of errors detected in this test: " & str(error_cnt.get - errs));

			--------------------------------------------------------------------
			errs := error_cnt.get;
			print(divider(short_div));
			log_info("Start Testing 'tb_reset'");
			for i in 0 to 10 loop
				tb_reset(clk, rst, i);
				tb_clk_period(clk, 10);
			end loop;
			log_info("Stop Testing procedures 'tb_reset'");
			log_info("Number of errors detected in this test: " & str(error_cnt.get - errs));

			print(divider(short_div));
			log_info("Test Case finished");

		------------------------------------------------------------------------
		-- tb_check_sl
		------------------------------------------------------------------------
		elsif (G_TEST_CASE = "tb_check_sl") then
			banner("Starting G_TEST_CASE:" & G_TEST_CASE);

			--------------------------------------------------------------------
			print(divider(short_div));
			log_info("Start Testing procedure 'tb_check(std_logic)'");

			for i in 0 to C_ALL_SL_VAL'length - 1 loop
				sig_sl <= C_ALL_SL_VAL(i);
				tb_clk_period(clk);

				for j in 0 to C_ALL_SL_VAL'length - 1 loop
					tb_check(sig_sl, C_ALL_SL_VAL(j), debug => true);
				end loop;
			end loop;
			log_info("Expected to get 8 * 8 - 8 = 56 errors in this test");
			tb_check(error_cnt.get, 56, "error_cnt doesn't have expected number of errors");
			error_cnt.decrement(56);
			log_info("Decremented 56 errors");
			tb_check(error_cnt.get, 0, "error_cnt wasn't reset to 0");

			log_info("Stop Testing procedure 'tb_check(std_logic)'");
			log_info("Number of errors detected in this test: " & str(error_cnt.get));

			--------------------------------------------------------------------
			print(divider(short_div));
			log_info("Test Case finished");

		------------------------------------------------------------------------
		-- tb_check_slv
		------------------------------------------------------------------------
		elsif (G_TEST_CASE = "tb_check_slv") then
			banner("Starting G_TEST_CASE:" & G_TEST_CASE);

			--------------------------------------------------------------------
			print(divider(short_div));
			log_info("Start Testing procedure 'tb_check(std_logic_vector)'");

			for i in C_SLV_8_TEST_VECTORS'range loop
				sig_slv_8 <= C_SLV_8_TEST_VECTORS(i);
				tb_check(sig_slv_8, C_SLV_8_TEST_VECTORS(i), "Expect this test to fail", debug => true);
				tb_clk_period(clk);
				tb_check(sig_slv_8, C_SLV_8_TEST_VECTORS(i), "Expect this test to succeed", debug => true);
			end loop;

			log_info("Expected to get C_SLV_8_TEST_VECTORS'length = " & str(C_SLV_8_TEST_VECTORS'length) & " errors in this test");
			tb_check(error_cnt.get, C_SLV_8_TEST_VECTORS'length, "error_cnt doesn't have expected number of errors");
			error_cnt.decrement(C_SLV_8_TEST_VECTORS'length);
			log_info("Decremented " & str(C_SLV_8_TEST_VECTORS'length) & " errors");
			tb_check(error_cnt.get, 0, "error_cnt wasn't reset to 0");

			log_info("Stop Testing procedure 'tb_check(std_logic_vector)'");

			--------------------------------------------------------------------
			print(divider(short_div));
			log_info("Test Case finished");

		------------------------------------------------------------------------
		-- Unknown
		------------------------------------------------------------------------
		else
			error_cnt.increment;
			log_failure("Unknown G_TEST_CASE=" & G_TEST_CASE);
		end if;

		tb_finish;

	end process;

end architecture tb;