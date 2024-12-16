----------------------------------------------------------------------------------------------------
-- @brief Standard Xbc Testbench Package
--
-- @author Rene Brglez <rene.brglez@gmail.com>
----------------------------------------------------------------------------------------------------
library std;
use std.env.all;
use std.textio.all;

library ieee;
use ieee.std_logic_1164.all;

library work;
use work.xbc_text_utils_pkg.all;
use work.xbc_testbench_shared_pkg.all;

package xbc_testbench_utils_pkg is

   -------------------------------------------------------------------------------------------------
   -- Clock & Reset
   -------------------------------------------------------------------------------------------------

   -- Generate simple clock
   procedure tb_clock (
         signal clk_o : out std_logic; -- clock output

         constant PERIOD_C : time -- there is no default clock period
      );

   -- Generate reset pulse of desired length
   procedure tb_reset (
         signal clk_i : in  std_logic; -- clock input
         signal rst_o : out std_logic; -- reset output

         constant POLARITY_C : in std_logic := '1'; -- reset polarity
         constant NUM_C      : in natural   := 1;   -- number clock periods for reset to be active
         constant TPD_C      : in time      := 0 ns -- driver delay
      );

   -------------------------------------------------------------------------------------------------
   -- Value check
   -------------------------------------------------------------------------------------------------

   -- Check val_i value against REF_C reference
   procedure tb_check (
         signal val_i : in std_logic; -- observed value

         constant REF_C       : in std_logic;       -- reference value
         constant ERR_MSG_C   : in string  := "";   -- error string
         constant TIME_UNIT_C : in string  := "ns"; -- time unit
         constant DBG_C       : in boolean := false -- optional debug
      );

   -- Check val_i value against REF_C reference
   procedure tb_check (
         signal val_i : in std_logic_vector; -- observed value

         constant REF_C       : in std_logic_vector; -- reference value
         constant ERR_MSG_C   : in string  := "";    -- error string
         constant TIME_UNIT_C : in string  := "ns";  -- time unit
         constant DBG_C       : in boolean := false  -- optional debug
      );

   -------------------------------------------------------------------------------------------------
   -- Others
   -------------------------------------------------------------------------------------------------
   -- Waits until val_i = REF_C or until timeout is reached. In case of timeout error is reported.
   procedure tb_wait_equal(
         signal val_i : in std_logic;

         constant REF_C     : in std_logic;
         constant TIMEOUT_C : in time;
         constant ERR_MSG_C : in string := ""
      );

   -- Waits until val_i = REF_C or until timeout is reached. In case of timeout error is reported.
   procedure tb_wait_equal(
         signal val_i : in std_logic_vector;

         constant REF_C     : in std_logic_vector;
         constant TIMEOUT_C : in time;
         constant ERR_MSG_C : in string := ""
      );

   -------------------------------------------------------------------------------------------------
   -- Clocking
   -------------------------------------------------------------------------------------------------

   -- Wait for a number of rising edges and TPD
   procedure tb_clk_period (
         signal clk_i : in std_logic; -- clock

         constant NUM_C : in natural := 1;   -- number clock periods to wait
         constant TPD_C : in time    := 0 ns -- final delay
      );

   -------------------------------------------------------------------------------------------------
   -- Global error counter and final error report
   -------------------------------------------------------------------------------------------------

   -- shared (global) error counter variable
   shared variable tb_error_cnt_v : ErrorCntProtectedType;

   -- procedure for finalizing a testbench
   procedure tb_report_error_cnt;

end xbc_testbench_utils_pkg;

package body xbc_testbench_utils_pkg is

   -------------------------------------------------------------------------------------------------
   -- Clock & Reset
   -------------------------------------------------------------------------------------------------

   -- Generate clock
   procedure tb_clock (
         signal clk_o : out std_logic; -- clock output

         constant PERIOD_C : time -- there is no default clock period
      ) is
   begin
      loop
         clk_o <= '1';
         wait for PERIOD_C / 2;
         clk_o <= '0';
         wait for PERIOD_C / 2;
      end loop;
   end tb_clock;

   -- Generate reset pulse of desired length (number of clock periods)
   procedure tb_reset (
         signal clk_i : in  std_logic;
         signal rst_o : out std_logic;

         constant POLARITY_C : in std_logic := '1'; -- reset polarity
         constant NUM_C      : in natural   := 1;   -- number clock periods for reset to be active
         constant TPD_C      : in time      := 0 ns -- driver delay
      ) is
   begin
      rst_o <= POLARITY_C after TPD_C;
      tb_clk_period(clk_i, NUM_C);
      rst_o <= not POLARITY_C after TPD_C;
   end tb_reset;

   -------------------------------------------------------------------------------------------------
   -- Clocking
   -------------------------------------------------------------------------------------------------

   -- Wait for a number of rising edges and TPD
   procedure tb_clk_period(
         signal clk_i : in std_logic;

         constant NUM_C : in natural := 1;   -- number clock periods to wait
         constant TPD_C : in time    := 0 ns -- final delay
      ) is
   begin
      for i in 0 to NUM_C - 1 loop
         wait until rising_edge(clk_i);
      end loop;

      if TPD_C > 0 ns then
         wait for TPD_C;
      end if;
   end tb_clk_period;

   -------------------------------------------------------------------------------------------------
   -- Value check
   -------------------------------------------------------------------------------------------------

   -- Check val_i value against REF_C reference
   procedure tb_check(
         signal val_i : in std_logic; -- observed value

         constant REF_C       : in std_logic;       -- reference value
         constant ERR_MSG_C   : in string  := "";   -- error string
         constant TIME_UNIT_C : in string  := "ns"; -- time unit
         constant DBG_C       : in boolean := false -- optional debug
      ) is
   begin
      -- check and report error
      if (val_i /= REF_C) then
         -- report error
         print(":: ERR: tb_check(std_logic): " & ERR_MSG_C & " @" & str(now, TIME_UNIT_C));
         print("   ref: " & str(REF_C));
         print("   val: " & str(val_i));
         -- increment error counter
         tb_error_cnt_v.increment;
      elsif DBG_C then
         -- print debug message
         print(":: DBG: tb_check(std_logic): " & ERR_MSG_C & " @" & str(now, TIME_UNIT_C));
         print("   val: " & str(val_i));
      end if;
   end tb_check;

   -- Check val_i value against REF_C reference
   procedure tb_check(
         signal val_i : in std_logic_vector; -- observed value

         constant REF_C       : in std_logic_vector; -- reference value
         constant ERR_MSG_C   : in string  := "";    -- error string
         constant TIME_UNIT_C : in string  := "ns";  -- time unit
         constant DBG_C       : in boolean := false  -- optional debug
      ) is
   begin
      -- check and report error
      if (val_i /= REF_C) then
         -- report error
         print(":: ERR: tb_check(std_logic_vector): " & ERR_MSG_C & " @" & str(now, TIME_UNIT_C));
         print("   ref: " & str(REF_C));
         print("   val: " & str(val_i));
         -- increment error counter
         tb_error_cnt_v.increment;
      elsif DBG_C then
         -- print debug message
         print(":: DBG: tb_check(std_logic_vector): " & ERR_MSG_C & " @" & str(now, TIME_UNIT_C));
         print("   val: " & str(val_i));
      end if;
   end tb_check;

   -------------------------------------------------------------------------------------------------
   -- Others
   -------------------------------------------------------------------------------------------------
   procedure tb_wait_equal(
         signal val_i : in std_logic;

         constant REF_C     : in std_logic;
         constant TIMEOUT_C : in time;
         constant ERR_MSG_C : in string := ""
      ) is
   begin

      if (val_i /= REF_C) then
         wait until val_i = REF_C for TIMEOUT_C;
         tb_check(val_i, REF_C, "tb_wait_equal timeout: " & ERR_MSG_C);
      end if;

   end tb_wait_equal;

   procedure tb_wait_equal(
         signal val_i : in std_logic_vector;

         constant REF_C     : in std_logic_vector;
         constant TIMEOUT_C : in time;
         constant ERR_MSG_C : in string := ""
      ) is
   begin

      if (val_i /= REF_C) then
         wait until val_i = REF_C for TIMEOUT_C;
         tb_check(val_i, REF_C, "tb_wait_equal timeout: " & ERR_MSG_C);
      end if;

   end tb_wait_equal;

   -------------------------------------------------------------------------------------------------
   -- Global error counter and error report
   -------------------------------------------------------------------------------------------------

   -- procedure for finalizing a testbench
   procedure tb_report_error_cnt is
   begin
      if tb_error_cnt_v.get > 0 then
         report "FAILURE" severity failure;
      else
         report "SUCCESS" severity note;
      end if;
   end tb_report_error_cnt;

end package body xbc_testbench_utils_pkg;