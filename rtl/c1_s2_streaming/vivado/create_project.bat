@echo off
REM Double-click (or run from cmd) on Windows to build the Vivado project.
REM If "vivado" is not found, first run your Vivado settings script, e.g.
REM   call C:\Xilinx\Vivado\2023.2\settings64.bat     (use your installed version)
cd /d "%~dp0\.."
vivado -mode batch -nojournal -nolog -source vivado\create_project.tcl
echo.
echo Open vivado\c1s2_proj\c1s2_proj.xpr in Vivado.
pause
