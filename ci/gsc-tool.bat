@echo off

xcopy /y .\ci\*.gscbin .\
rm .\scripts\mp\bots_adapter_codxe.gsc

gsc-tool.exe -m comp -g iw5 -s pc .\
