----------------------------------------------------------------------------------------------------
-- @brief Log Utility Package
--
-- @author Rene Brglez <rene.brglez@gmail.com>
--
-- @license
-- This project is licensed under the MIT License.
-- See the LICENSE file in the root of this repository for full details.
----------------------------------------------------------------------------------------------------

library xbc;
use xbc.text_utils_pkg.all;

package log_utils_pkg is

    ----------------------------------------------------------------------------
    -- Logging procedures
    ----------------------------------------------------------------------------
    procedure log(
            constant msg       : string;
            constant log_type  : string := "INFO";
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        );

    procedure log_debug(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        );

    procedure log_info(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        );

    procedure log_warning(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        );

    procedure log_error(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        );

    procedure log_failure(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        );

    ----------------------------------------------------------------------------
    -- Banner
    ----------------------------------------------------------------------------

    function divider(
            constant div_len : in natural   := 80;
            constant div_chr : in character := '-'
        ) return string;

    procedure banner(
            constant msg     : in string;
            constant div_len : in natural   := 80;
            constant div_chr : in character := '-'
        );

end package log_utils_pkg;

package body log_utils_pkg is

    ----------------------------------------------------------------------------
    -- Logging procedures
    ----------------------------------------------------------------------------
    procedure log(
            constant msg       : string;
            constant log_type  : string := "INFO";
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        ) is
    begin
        print(log_type & HT & "@" & str(now, time_unit) & HT & log_name & HT & msg);
    end procedure;

    procedure log_debug(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        ) is
    begin
        log(msg, "DEBUG", log_name, time_unit);
    end procedure;

    procedure log_info(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        ) is
    begin
        log(msg, "INFO", log_name, time_unit);
    end procedure;

    procedure log_warning(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        ) is
    begin
        log(msg, "WARNING", log_name, time_unit);
    end procedure;


    procedure log_error(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        ) is
    begin
        log(msg, "ERROR", log_name, time_unit);
    end procedure;

    procedure log_failure(
            constant msg       : string;
            constant log_name  : string := "default";
            constant time_unit : string := "ns"
        ) is
    begin
        log(msg, "FAILURE", log_name, time_unit);
    end procedure;

    ----------------------------------------------------------------------------
    -- Banner
    ----------------------------------------------------------------------------
    function divider(
            constant div_len : in natural   := 80;
            constant div_chr : in character := '-'
        ) return string is
        variable div : string(1 to div_len) := (others => div_chr);
    begin
        return div;
    end function;

    procedure banner(
            constant msg     : in string;
            constant div_len : in natural   := 80;
            constant div_chr : in character := '-'
        ) is
    begin
        print(divider(div_len, div_chr));
        print(msg);
        print(divider(div_len, div_chr));
    end procedure;

end package body log_utils_pkg;
