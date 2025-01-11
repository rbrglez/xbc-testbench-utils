----------------------------------------------------------------------------------------------------
-- @brief XBC Testbench Context
--
-- @author Rene Brglez <rene.brglez@gmail.com>
--
-- @license
-- This project is licensed under the MIT License.
-- See the LICENSE file in the root of this repository for full details.
----------------------------------------------------------------------------------------------------

context xbc_testbench_context is
    library xbc;
    use xbc.text_utils_pkg.all;
    use xbc.log_utils_pkg.all;
    use xbc.testbench_shared_pkg.all;
    use xbc.testbench_utils_pkg.all;
end context;