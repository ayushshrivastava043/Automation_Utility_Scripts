#!/bin/bash

# 🤖 Chatbot Application Startup Script
# This script starts the Chatbot application with proper environment setup

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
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

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check if a service is running
service_running() {
    pgrep -f "$1" >/dev/null 2>&1
}

# Function to check if a port is in use
port_in_use() {
    lsof -i :$1 >/dev/null 2>&1
}

# Function to kill process on port
kill_port() {
    if port_in_use $1; then
        print_warning "Port $1 is in use. Killing existing process..."
        lsof -ti:$1 | xargs kill -9 2>/dev/null || true
        sleep 2
    fi
}

# Main startup function
start_chatbot() {
    print_status "Starting Chatbot Application..."
    
    # Check if we're in the right directory
    if [ ! -f "api/endpoints/main.py" ]; then
        print_error "Please run this script from the Chatbot/fin directory"
        exit 1
    fi
    
    # Check Python installation
    if ! command_exists python3; then
        print_error "Python 3 is not installed"
        exit 1
    fi
    
    print_status "Python version: $(python3 --version)"
    
    # Check if virtual environment exists
    if [ ! -d "venv" ]; then
        print_warning "Virtual environment not found. Creating one..."
        python3 -m venv venv
    fi
    
    # Activate virtual environment
    print_status "Activating virtual environment..."
    source venv/bin/activate
    
    # Install/upgrade dependencies
    print_status "Checking dependencies..."
    pip install --upgrade pip
    pip install -r deployment/configs/requirements.txt
    
    # Create logs directory if it doesn't exist
    mkdir -p logs
    
    # Check configuration
    if [ ! -f "config/.env" ]; then
        print_warning "Configuration file not found. Creating from example..."
        if [ -f "config/.env.example" ]; then
            cp config/.env.example config/.env
            print_warning "Please edit config/.env with your settings before starting"
        else
            print_error "No configuration template found. Please create config/.env"
            exit 1
        fi
    fi
    
    # Load environment variables
    if [ -f "config/.env" ]; then
        print_status "Loading environment variables..."
        export $(cat config/.env | grep -v '^#' | xargs)
    fi
    
    # Check database connection
    print_status "Checking database connection..."
    if command_exists mysql; then
        if ! mysql -u"$DB_USER" -p"$DB_PASSWORD" -h"$DB_HOST" -P"$DB_PORT" -e "USE $DB_NAME;" 2>/dev/null; then
            print_warning "Database connection failed. Please check your database configuration."
        else
            print_success "Database connection successful"
        fi
    else
        print_warning "MySQL client not found. Skipping database check."
    fi
    
    # Check Redis connection
    print_status "Checking Redis connection..."
    if command_exists redis-cli; then
        if ! redis-cli -h "$REDIS_HOST" -p "$REDIS_PORT" ping >/dev/null 2>&1; then
            print_warning "Redis connection failed. Please check your Redis configuration."
        else
            print_success "Redis connection successful"
        fi
    else
        print_warning "Redis client not found. Skipping Redis check."
    fi
    
    # Kill any existing processes on the server port
    SERVER_PORT=${SERVER_PORT:-5000}
    kill_port $SERVER_PORT
    
    # Start the application
    print_status "Starting Chatbot server on port $SERVER_PORT..."
    print_status "Logs will be written to logs/app.log"
    
    # Start the application in the background
    nohup python api/endpoints/main.py > logs/app.log 2>&1 &
    CHATBOT_PID=$!
    
    # Wait a moment for the server to start
    sleep 3
    
    # Check if the server started successfully
    if kill -0 $CHATBOT_PID 2>/dev/null; then
        print_success "Chatbot server started successfully (PID: $CHATBOT_PID)"
        print_success "Server URL: http://localhost:$SERVER_PORT"
        print_status "To stop the server, run: ./scripts/stop.sh"
        print_status "To view logs, run: tail -f logs/app.log"
        
        # Save PID to file for stop script
        echo $CHATBOT_PID > .chatbot.pid
        
        # Show recent logs
        print_status "Recent logs:"
        tail -n 10 logs/app.log
    else
        print_error "Failed to start Chatbot server"
        print_status "Check logs/app.log for details"
        exit 1
    fi
}

# Function to show help
show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help     Show this help message"
    echo "  -d, --debug    Start in debug mode"
    echo "  -p, --port     Specify custom port (default: 5000)"
    echo ""
    echo "Examples:"
    echo "  $0              # Start with default settings"
    echo "  $0 --debug      # Start in debug mode"
    echo "  $0 --port 8080  # Start on port 8080"
}

# Parse command line arguments
DEBUG_MODE=false
CUSTOM_PORT=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -d|--debug)
            DEBUG_MODE=true
            shift
            ;;
        -p|--port)
            CUSTOM_PORT="$2"
            shift 2
            ;;
        *)
            print_error "Unknown option: $1"
            show_help
            exit 1
            ;;
    esac
done

# Set custom port if specified
if [ ! -z "$CUSTOM_PORT" ]; then
    export SERVER_PORT=$CUSTOM_PORT
fi

# Set debug mode if specified
if [ "$DEBUG_MODE" = true ]; then
    export SERVER_DEBUG=true
    export LOG_LEVEL=DEBUG
fi

# Run the startup function
start_chatbot 