----------------------------------------------------------------------------------------------------
-- @brief Standard Testbench Utility Package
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

library xbc;
use xbc.text_utils_pkg.all;
use xbc.log_utils_pkg.all;
use xbc.testbench_shared_pkg.all;

package testbench_utils_pkg is

    ----------------------------------------------------------------------------
    -- Clock & Reset
    ----------------------------------------------------------------------------

    -- Generate simple clock
    procedure tb_clock (
            signal clk      : out std_logic; -- clock output
            constant period : in  time       -- there is no default clock period
        );

    -- Generate reset pulse of desired length
    procedure tb_reset (
            signal clk        : in  std_logic;        -- clock input
            signal rst        : out std_logic;        -- reset output
            constant num      : in  natural   := 1;   -- number clock periods for reset to be active
            constant polarity : in  std_logic := '1'; -- reset polarity
            constant tpd      : in  time      := 0 ns -- driver delay
        );

    ----------------------------------------------------------------------------
    -- Value check
    ----------------------------------------------------------------------------
    procedure tb_check_generic(
            constant got           : in string;
            constant expected      : in string;
            constant proc_name     : in string;
            constant error_log_msg : in string;
            constant debug_log_msg : in string;
            constant time_unit     : in string;
            constant debug         : in boolean
        );

    procedure tb_check (
            constant got       : in std_logic;       -- observed value
            constant expected  : in std_logic;       -- expected value
            constant msg       : in string  := "";   -- error string
            constant time_unit : in string  := "ns"; -- time unit
            constant debug     : in boolean := false -- optional debug
        );

    procedure tb_check (
            constant got       : in std_logic_vector; -- observed value
            constant expected  : in std_logic_vector; -- reference value
            constant msg       : in string  := "";    -- error string
            constant time_unit : in string  := "ns";  -- time unit
            constant debug     : in boolean := false  -- optional debug
        );

    procedure tb_check (
            constant got       : in integer;         -- observed value
            constant expected  : in integer;         -- reference value
            constant msg       : in string  := "";   -- error string
            constant time_unit : in string  := "ns"; -- time unit
            constant debug     : in boolean := false -- optional debug
        );

    procedure tb_check (
            constant got       : in time;            -- observed value
            constant expected  : in time;            -- reference value
            constant msg       : in string  := "";   -- error string
            constant time_unit : in string  := "ns"; -- time unit
            constant debug     : in boolean := false -- optional debug
        );

    ----------------------------------------------------------------------------
    -- Others
    ----------------------------------------------------------------------------
    -- Waits until got = expected or until timeout is reached. In case of timeout error is reported.
    procedure tb_wait_equal(
            signal got        : in std_logic;
            constant expected : in std_logic;
            constant timeout  : in time;
            constant msg      : in string := ""
        );

    -- Waits until got = expected or until timeout is reached. In case of timeout error is reported.
    procedure tb_wait_equal(
            signal got        : in std_logic_vector;
            constant expected : in std_logic_vector;
            constant timeout  : in time;
            constant msg      : in string := ""
        );

    ----------------------------------------------------------------------------
    -- Clocking
    ----------------------------------------------------------------------------

    -- Wait for a number of rising edges and TPD
    procedure tb_clk_period (
            signal clk   : in std_logic;      -- clock
            constant num : in natural := 1;   -- number clock periods to wait
            constant tpd : in time    := 0 ns -- final delay
        );

    ----------------------------------------------------------------------------
    -- Global error counter and final error report
    ----------------------------------------------------------------------------

    -- shared (global) error counter variable
    shared variable error_cnt : error_cnt_t;

    -- procedure for finalizing a testbench
    procedure tb_finish;

end testbench_utils_pkg;

package body testbench_utils_pkg is

    ----------------------------------------------------------------------------
    -- Clock & Reset
    ----------------------------------------------------------------------------

    -- Generate clock
    procedure tb_clock (
            signal clk      : out std_logic; -- clock output
            constant period : in  time       -- there is no default clock period
        ) is
    begin
        loop
            clk <= '1';
            wait for period / 2;
            clk <= '0';
            wait for period / 2;
        end loop;
    end tb_clock;

    -- Generate reset pulse of desired length (number of clock periods)
    procedure tb_reset (
            signal clk        : in  std_logic;
            signal rst        : out std_logic;
            constant num      : in  natural   := 1;   -- number clock periods for reset to be active
            constant polarity : in  std_logic := '1'; -- reset polarity
            constant tpd      : in  time      := 0 ns -- driver delay
        ) is
    begin
        rst <= polarity after tpd;
        tb_clk_period(clk, num);
        rst <= not polarity after tpd;
    end tb_reset;

    ----------------------------------------------------------------------------
    -- Clocking
    ----------------------------------------------------------------------------

    -- Wait for a number of rising edges and TPD
    procedure tb_clk_period(
            signal clk   : in std_logic;
            constant num : in natural := 1;   -- number clock periods to wait
            constant tpd : in time    := 0 ns -- final delay
        ) is
    begin
        for i in 0 to num - 1 loop
            wait until rising_edge(clk);
        end loop;

        if tpd > 0 ns then
            wait for tpd;
        end if;
    end tb_clk_period;

    ----------------------------------------------------------------------------
    -- Value check
    ----------------------------------------------------------------------------
    procedure tb_check_generic(
            constant got           : in string;
            constant expected      : in string;
            constant proc_name     : in string;
            constant error_log_msg : in string;
            constant debug_log_msg : in string;
            constant time_unit     : in string;
            constant debug         : in boolean
        ) is
    begin
        -- check and report error
        if (got /= expected) then
            -- report error
            log_error(
                msg       => error_log_msg,
                log_name  => proc_name,
                time_unit => time_unit
            );
            -- increment error counter
            error_cnt.increment;
        elsif debug then
            -- print debug message
            log_debug(
                msg       => debug_log_msg,
                log_name  => proc_name,
                time_unit => time_unit
            );
        end if;
    end procedure;

    procedure tb_check(
            constant got       : in std_logic;       -- observed value
            constant expected  : in std_logic;       -- reference value
            constant msg       : in string  := "";   -- error string
            constant time_unit : in string  := "ns"; -- time unit
            constant debug     : in boolean := false -- optional debug
        ) is
        constant proc_name     : string := "tb_check(std_logic)";
        constant error_log_msg : string := msg & HT & "got " & str(got) & ", expected " & str(expected);
        constant debug_log_msg : string := msg & HT & "got " & str(got) & ", check passed";
    begin
        tb_check_generic(str(got), str(expected), proc_name, error_log_msg, debug_log_msg, time_unit, debug);
    end tb_check;

    procedure tb_check(
            constant got       : in std_logic_vector; -- observed value
            constant expected  : in std_logic_vector; -- reference value
            constant msg       : in string  := "";    -- error string
            constant time_unit : in string  := "ns";  -- time unit
            constant debug     : in boolean := false  -- optional debug
        ) is
        constant proc_name     : string := "tb_check(std_logic)";
        constant error_log_msg : string := msg & HT & "got 0x" & hstr(got) & ", expected 0x" & hstr(expected);
        constant debug_log_msg : string := msg & HT & "got 0x" & hstr(got) & ", check passed";
    begin
        tb_check_generic(str(got), str(expected), proc_name, error_log_msg, debug_log_msg, time_unit, debug);
    end tb_check;

    procedure tb_check(
            constant got       : in integer;         -- observed value
            constant expected  : in integer;         -- reference value
            constant msg       : in string  := "";   -- error string
            constant time_unit : in string  := "ns"; -- time unit
            constant debug     : in boolean := false -- optional debug
        ) is
        constant proc_name     : string := "tb_check(integer)";
        constant error_log_msg : string := msg & HT & "got " & str(got) & ", expected " & str(expected);
        constant debug_log_msg : string := msg & HT & "got " & str(got) & ", check passed";
    begin
        tb_check_generic(str(got), str(expected), proc_name, error_log_msg, debug_log_msg, time_unit, debug);
    end tb_check;

    procedure tb_check(
            constant got       : in time;            -- observed value
            constant expected  : in time;            -- reference value
            constant msg       : in string  := "";   -- error string
            constant time_unit : in string  := "ns"; -- time unit
            constant debug     : in boolean := false -- optional debug
        ) is
        constant proc_name     : string := "tb_check(time)";
        constant error_log_msg : string := msg & HT & "got " & str(got) & ", expected " & str(expected);
        constant debug_log_msg : string := msg & HT & "got " & str(got) & ", check passed";
    begin
        tb_check_generic(str(got), str(expected), proc_name, error_log_msg, debug_log_msg, time_unit, debug);
    end tb_check;

    ----------------------------------------------------------------------------
    -- Others
    ----------------------------------------------------------------------------
    procedure tb_wait_equal(
            signal got        : in std_logic;
            constant expected : in std_logic;
            constant timeout  : in time;
            constant msg      : in string := ""
        ) is
    begin
        if (got /= expected) then
            wait until got = expected for timeout;
            tb_check(got, expected, "tb_wait_equal timeout: " & msg);
        end if;
    end tb_wait_equal;

    procedure tb_wait_equal(
            signal got        : in std_logic_vector;
            constant expected : in std_logic_vector;
            constant timeout  : in time;
            constant msg      : in string := ""
        ) is
    begin
        if (got /= expected) then
            wait until got = expected for timeout;
            tb_check(got, expected, "tb_wait_equal timeout: " & msg);
        end if;
    end tb_wait_equal;

    ----------------------------------------------------------------------------
    -- Global error counter and error report
    ----------------------------------------------------------------------------

    -- procedure for finalizing a testbench
    procedure tb_finish is
    begin
        if error_cnt.get > 0 then
            log_failure("Simulation Failed with " & str(error_cnt.get) & " error(s)", "tb_finish");
        else
            log_info("Simulation succeded", "tb_finish");
        end if;

        std.env.finish(error_cnt.get);
    end tb_finish;

end package body testbench_utils_pkg;