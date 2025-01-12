----------------------------------------------------------------------------------------------------
-- @brief Definition of protected types to be used for shared variables
--
-- @author Rene Brglez <rene.brglez@gmail.com>
--
-- @license
-- This project is licensed under the MIT License.
-- See the LICENSE file in the root of this repository for full details.
----------------------------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package testbench_shared_pkg is

    ----------------------------------------------------------------------------
    -- Global error counter
    ----------------------------------------------------------------------------

    -- protected data type for error counter
    type error_cnt_t is protected
        impure function get return natural;
        procedure set (val       : natural := 0);
        procedure increment (val : natural := 1);
        procedure decrement (val : natural := 1);
        end protected error_cnt_t;

end testbench_shared_pkg;

package body testbench_shared_pkg is

    ----------------------------------------------------------------------------
    -- Global error counter
    ----------------------------------------------------------------------------

    -- protected data type for error counter
    type error_cnt_t is protected body
        variable cnt_v : natural := 0;
        -- getter
        impure function get return natural is
        begin
            return cnt_v;
        end function get;

        -- setter
        procedure set (val : natural := 0) is
        begin
            cnt_v := val;
        end procedure set;

        -- increment
        procedure increment (val : natural := 1) is
        begin
            cnt_v := cnt_v + val;
        end procedure increment;

        -- decrement
        procedure decrement (val : natural := 1) is
        begin
            cnt_v := cnt_v - val;
        end procedure decrement;
        end protected body error_cnt_t;

end package body testbench_shared_pkg;
