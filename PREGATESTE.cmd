@echo off
rem VIctory Bogdy V2.4: pre-compileaza shaderele si pipeline-urile inainte de pornirea jocului (PREPARE_AMD).
call "%~dp0scripts\START_PACKAGE.cmd" ro prepare
exit /b %ERRORLEVEL%
