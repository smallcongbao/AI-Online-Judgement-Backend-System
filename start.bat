@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

:: 在线判题系统启动脚本 (Windows版本)

set "RED=[91m"
set "GREEN=[92m"
set "YELLOW=[93m"
set "BLUE=[94m"
set "NC=[0m"

:: 打印带颜色的信息
:print_info
echo %BLUE%[INFO]%NC% %~1
goto :eof

:print_success
echo %GREEN%[SUCCESS]%NC% %~1
goto :eof

:print_warning
echo %YELLOW%[WARNING]%NC% %~1
goto :eof

:print_error
echo %RED%[ERROR]%NC% %~1
goto :eof

:: 检查Docker是否运行
:check_docker
call :print_info "检查Docker状态..."
docker info >nul 2>&1
if %errorlevel% neq 0 (
    call :print_error "Docker未运行，请先启动Docker"
    exit /b 1
)
call :print_success "Docker运行正常"
goto :eof

:: 检查端口占用
:check_ports
call :print_info "检查端口占用..."
set "occupied_ports="
for %%p in (8000 8010 8020 8030 8040 8050 8060 8070 8080 8090 3306 6379 8848 5672 5051) do (
    netstat -an | findstr ":%%p " >nul 2>&1
    if !errorlevel! equ 0 (
        set "occupied_ports=!occupied_ports! %%p"
    )
)

if not "!occupied_ports!"=="" (
    call :print_warning "以下端口被占用: !occupied_ports!"
    call :print_warning "请停止使用这些端口的服务或修改配置"
    set /p "continue=是否继续? (y/N): "
    if /i not "!continue!"=="y" (
        exit /b 1
    )
)
goto :eof

:: 启动基础服务
:start_infrastructure
call :print_info "启动基础设施服务..."

:: 启动MySQL、Redis、Nacos、RabbitMQ等基础服务
docker-compose up -d mysql redis nacos rabbitmq go-judge

call :print_info "等待服务就绪..."

:: 等待MySQL启动
call :print_info "等待MySQL启动..."
:wait_mysql
docker-compose exec -T mysql mysqladmin ping -h localhost --silent >nul 2>&1
if %errorlevel% neq 0 (
    timeout /t 2 >nul
    goto wait_mysql
)
call :print_success "MySQL已就绪"

:: 等待Redis启动
call :print_info "等待Redis启动..."
:wait_redis
docker-compose exec -T redis redis-cli ping | findstr PONG >nul 2>&1
if %errorlevel% neq 0 (
    timeout /t 2 >nul
    goto wait_redis
)
call :print_success "Redis已就绪"

:: 等待Nacos启动
call :print_info "等待Nacos启动..."
:wait_nacos
curl -f http://localhost:8848/nacos/v1/console/health/readiness >nul 2>&1
if %errorlevel% neq 0 (
    timeout /t 5 >nul
    goto wait_nacos
)
call :print_success "Nacos已就绪"

call :print_success "所有基础设施服务已就绪!"
goto :eof

:: 编译项目
:build_project
call :print_info "编译项目..."
mvn clean compile -q
if %errorlevel% neq 0 (
    call :print_error "项目编译失败"
    exit /b 1
)
call :print_success "项目编译成功"
goto :eof

:: 启动微服务
:start_services
call :print_info "启动微服务..."

:: 创建日志目录
if not exist logs mkdir logs

:: 定义服务启动顺序
set "services=gateway-service user-service problem-service judge-service submission-service contest-service discussion-service ai-service test-service notification-service"

for %%s in (%services%) do (
    call :print_info "启动 %%s..."
    cd %%s
    
    :: 后台启动服务
    start /b mvn spring-boot:run -Dspring-boot.run.jvmArguments="-Dfile.encoding=UTF-8" > ..\logs\%%s.log 2>&1
    
    cd ..
    
    :: 等待服务启动
    timeout /t 10 >nul
    
    call :print_success "%%s 已启动"
)
goto :eof

:: 检查服务状态
:check_services
call :print_info "检查服务状态..."

set "services_info=Gateway:8000 User:8010 Problem:8020 Judge:8030 Submission:8040 Contest:8050 Discussion:8060 AI:8070 Test:8080 Notification:8090"

for %%s in (%services_info%) do (
    for /f "tokens=1,2 delims=:" %%a in ("%%s") do (
        curl -f http://localhost:%%b/actuator/health >nul 2>&1
        if !errorlevel! equ 0 (
            call :print_success "%%a 服务运行正常"
        ) else (
            call :print_error "%%a 服务无响应"
        )
    )
)
goto :eof

:: 停止所有服务
:stop_services
call :print_info "停止所有服务..."

:: 停止Spring Boot应用进程
for /f "tokens=2" %%i in ('tasklist /fi "imagename eq java.exe" /fo table /nh') do (
    taskkill /pid %%i /f >nul 2>&1
)

:: 停止Docker容器
docker-compose down

call :print_success "所有服务已停止"
goto :eof

:: 查看日志
:show_logs
if "%~1"=="" (
    call :print_error "请指定服务名称"
    call :print_info "可用服务: gateway-service, user-service, problem-service, judge-service, submission-service, contest-service, discussion-service, ai-service, test-service, notification-service"
    exit /b 1
)

if exist "logs\%~1.log" (
    powershell -command "Get-Content -Path 'logs\%~1.log' -Wait"
) else (
    call :print_error "未找到 %~1 的日志文件"
    exit /b 1
)
goto :eof

:: 显示帮助信息
:show_help
echo 在线判题系统启动脚本 (Windows版本)
echo.
echo 用法: %~nx0 [COMMAND]
echo.
echo 命令:
echo   start         启动所有服务 (默认)
echo   stop          停止所有服务
echo   restart       重启所有服务
echo   status        检查服务状态
echo   logs ^<service^> 查看指定服务日志
echo   infrastructure 仅启动基础设施服务
echo   help          显示帮助信息
echo.
echo 示例:
echo   %~nx0 start              # 启动所有服务
echo   %~nx0 logs user-service  # 查看用户服务日志
echo   %~nx0 status             # 检查服务状态
goto :eof

:: 主逻辑
set "cmd=%~1"
if "%cmd%"=="" set "cmd=start"

if "%cmd%"=="start" (
    call :print_info "启动在线判题系统..."
    call :check_docker
    call :check_ports
    call :start_infrastructure
    call :build_project
    call :start_services
    call :check_services
    call :print_success "在线判题系统启动成功!"
    call :print_info "访问地址:"
    call :print_info "  - 网关: http://localhost:8000"
    call :print_info "  - API文档: http://localhost:8000/swagger-ui.html"
    call :print_info "  - Nacos: http://localhost:8848/nacos (nacos/nacos)"
    call :print_info "  - RabbitMQ: http://localhost:15672 (admin/admin123)"
) else if "%cmd%"=="stop" (
    call :stop_services
) else if "%cmd%"=="restart" (
    call :stop_services
    timeout /t 5 >nul
    call "%~f0" start
) else if "%cmd%"=="status" (
    call :check_services
) else if "%cmd%"=="logs" (
    call :show_logs %~2
) else if "%cmd%"=="infrastructure" (
    call :print_info "仅启动基础设施服务..."
    call :check_docker
    call :start_infrastructure
    call :print_success "基础设施服务启动完成!"
) else if "%cmd%"=="help" (
    call :show_help
) else if "%cmd%"=="-h" (
    call :show_help
) else if "%cmd%"=="--help" (
    call :show_help
) else (
    call :print_error "未知命令: %cmd%"
    call :show_help
    exit /b 1
)

endlocal