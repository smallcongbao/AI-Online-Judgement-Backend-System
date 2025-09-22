#!/bin/bash

# 在线判题系统启动脚本

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的信息
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查Docker是否运行
check_docker() {
    if ! docker info >/dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker first."
        exit 1
    fi
    print_success "Docker is running"
}

# 检查端口占用
check_ports() {
    local ports=(8000 8010 8020 8030 8040 8050 8060 8070 8080 8090 3306 6379 8848 5672 5051)
    local occupied_ports=()
    
    for port in "${ports[@]}"; do
        if netstat -tuln | grep ":$port " >/dev/null 2>&1; then
            occupied_ports+=($port)
        fi
    done
    
    if [ ${#occupied_ports[@]} -gt 0 ]; then
        print_warning "The following ports are occupied: ${occupied_ports[*]}"
        print_warning "Please stop the services using these ports or modify the configuration"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
}

# 启动基础服务
start_infrastructure() {
    print_info "Starting infrastructure services..."
    
    # 启动MySQL、Redis、Nacos、RabbitMQ等基础服务
    docker-compose up -d mysql redis nacos rabbitmq go-judge
    
    print_info "Waiting for services to be ready..."
    
    # 等待MySQL启动
    print_info "Waiting for MySQL..."
    until docker-compose exec -T mysql mysqladmin ping -h localhost --silent; do
        sleep 2
    done
    print_success "MySQL is ready"
    
    # 等待Redis启动
    print_info "Waiting for Redis..."
    until docker-compose exec -T redis redis-cli ping | grep PONG; do
        sleep 2
    done
    print_success "Redis is ready"
    
    # 等待Nacos启动
    print_info "Waiting for Nacos..."
    until curl -f http://localhost:8848/nacos/v1/console/health/readiness >/dev/null 2>&1; do
        sleep 5
    done
    print_success "Nacos is ready"
    
    print_success "All infrastructure services are ready!"
}

# 编译项目
build_project() {
    print_info "Building the project..."
    
    if mvn clean compile -q; then
        print_success "Project built successfully"
    else
        print_error "Failed to build project"
        exit 1
    fi
}

# 启动微服务
start_services() {
    print_info "Starting microservices..."
    
    # 定义服务启动顺序
    local services=("gateway-service" "user-service" "problem-service" "judge-service" "submission-service" "contest-service" "discussion-service" "ai-service" "test-service" "notification-service")
    
    for service in "${services[@]}"; do
        print_info "Starting $service..."
        cd $service
        
        # 后台启动服务
        nohup mvn spring-boot:run -Dspring-boot.run.jvmArguments="-Dfile.encoding=UTF-8" > ../logs/${service}.log 2>&1 &
        
        # 保存PID
        echo $! > ../logs/${service}.pid
        
        cd ..
        
        # 等待服务启动
        sleep 10
        
        print_success "$service started"
    done
}

# 检查服务状态
check_services() {
    print_info "Checking service status..."
    
    local services=(
        "Gateway:8000"
        "User:8010"
        "Problem:8020"
        "Judge:8030"
        "Submission:8040"
        "Contest:8050"
        "Discussion:8060"
        "AI:8070"
        "Test:8080"
        "Notification:8090"
    )
    
    for service_info in "${services[@]}"; do
        IFS=':' read -r service_name port <<< "$service_info"
        
        if curl -f http://localhost:$port/actuator/health >/dev/null 2>&1; then
            print_success "$service_name service is healthy"
        else
            print_error "$service_name service is not responding"
        fi
    done
}

# 停止所有服务
stop_services() {
    print_info "Stopping all services..."
    
    # 停止Spring Boot应用
    if [ -d "logs" ]; then
        for pidfile in logs/*.pid; do
            if [ -f "$pidfile" ]; then
                pid=$(cat "$pidfile")
                if kill -0 "$pid" 2>/dev/null; then
                    print_info "Stopping process $pid..."
                    kill "$pid"
                fi
                rm -f "$pidfile"
            fi
        done
    fi
    
    # 停止Docker容器
    docker-compose down
    
    print_success "All services stopped"
}

# 查看日志
show_logs() {
    local service=$1
    if [ -z "$service" ]; then
        print_error "Please specify a service name"
        print_info "Available services: gateway-service, user-service, problem-service, judge-service, submission-service, contest-service, discussion-service, ai-service, test-service, notification-service"
        exit 1
    fi
    
    if [ -f "logs/${service}.log" ]; then
        tail -f "logs/${service}.log"
    else
        print_error "Log file for $service not found"
        exit 1
    fi
}

# 显示帮助信息
show_help() {
    echo "在线判题系统启动脚本"
    echo
    echo "用法: $0 [COMMAND]"
    echo
    echo "命令:"
    echo "  start         启动所有服务（默认）"
    echo "  stop          停止所有服务"
    echo "  restart       重启所有服务"
    echo "  status        检查服务状态"
    echo "  logs <service> 查看指定服务日志"
    echo "  infrastructure 仅启动基础设施服务"
    echo "  help          显示帮助信息"
    echo
    echo "示例:"
    echo "  $0 start              # 启动所有服务"
    echo "  $0 logs user-service  # 查看用户服务日志"
    echo "  $0 status             # 检查服务状态"
}

# 创建日志目录
mkdir -p logs

# 主逻辑
case "${1:-start}" in
    "start")
        print_info "Starting Online Judge System..."
        check_docker
        check_ports
        start_infrastructure
        build_project
        start_services
        check_services
        print_success "Online Judge System started successfully!"
        print_info "Access URLs:"
        print_info "  - Gateway: http://localhost:8000"
        print_info "  - API Docs: http://localhost:8000/swagger-ui.html"
        print_info "  - Nacos: http://localhost:8848/nacos (nacos/nacos)"
        print_info "  - RabbitMQ: http://localhost:15672 (admin/admin123)"
        ;;
    "stop")
        stop_services
        ;;
    "restart")
        stop_services
        sleep 5
        $0 start
        ;;
    "status")
        check_services
        ;;
    "logs")
        show_logs $2
        ;;
    "infrastructure")
        print_info "Starting infrastructure services only..."
        check_docker
        start_infrastructure
        print_success "Infrastructure services started!"
        ;;
    "help"|"-h"|"--help")
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac