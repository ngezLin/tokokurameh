@echo off
cd /d "%~dp0"
set "TEST_MYSQL_DSN=root:root@tcp(127.0.0.1:3307)/kd_test?charset=utf8mb4&parseTime=True&loc=Local"
set "JWT_SECRET=test-secret"
go test ./src/routes/ %* -v
