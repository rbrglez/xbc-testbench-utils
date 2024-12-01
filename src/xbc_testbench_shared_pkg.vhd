----------------------------------------------------------------------------------------------------
-- @brief Definition of protected types to be used for shared variables
--
-- @author Rene Brglez <rene.brglez@gmail.com>
----------------------------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package xbc_testbench_shared_pkg is

   -----------------------------------------------------------------------------
   -- Global error counter
   -----------------------------------------------------------------------------

   -- protected data type for error counter
   type ErrorCntProtectedType is protected
      impure function get return natural;
      procedure       set (val : natural := 0);
      procedure       increment (val : natural := 1);
      procedure       decrement (val : natural := 1);
   end protected ErrorCntProtectedType;

end xbc_testbench_shared_pkg;

package body xbc_testbench_shared_pkg is

   -------------------------------------------------------------------------------------------------
   -- Global error counter
   -------------------------------------------------------------------------------------------------

   -- protected data type for error counter
   type ErrorCntProtectedType is protected body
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
   end protected body ErrorCntProtectedType;

end package body xbc_testbench_shared_pkg;
