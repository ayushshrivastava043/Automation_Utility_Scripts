#!/bin/bash

# 🤖 Chatbot Application Stop Script
# This script stops the Chatbot application gracefully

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

# Function to check if a process is running
process_running() {
    kill -0 $1 2>/dev/null
}

# Function to stop the application
stop_chatbot() {
    print_status "Stopping Chatbot Application..."
    
    # Check if PID file exists
    if [ ! -f ".chatbot.pid" ]; then
        print_warning "PID file not found. Looking for running Chatbot processes..."
        
        # Try to find Chatbot processes
        CHATBOT_PIDS=$(pgrep -f "python.*main.py" 2>/dev/null || echo "")
        
        if [ -z "$CHATBOT_PIDS" ]; then
            print_warning "No running Chatbot processes found"
            return 0
        else
            print_status "Found Chatbot processes: $CHATBOT_PIDS"
        fi
    else
        CHATBOT_PID=$(cat .chatbot.pid)
        print_status "Found PID: $CHATBOT_PID"
        
        # Check if the process is still running
        if ! process_running $CHATBOT_PID; then
            print_warning "Process $CHATBOT_PID is not running"
            rm -f .chatbot.pid
            return 0
        fi
        
        CHATBOT_PIDS=$CHATBOT_PID
    fi
    
    # Stop each process
    for pid in $CHATBOT_PIDS; do
        if process_running $pid; then
            print_status "Stopping process $pid..."
            
            # Try graceful shutdown first
            kill -TERM $pid
            
            # Wait for graceful shutdown
            for i in {1..10}; do
                if ! process_running $pid; then
                    print_success "Process $pid stopped gracefully"
                    break
                fi
                sleep 1
            done
            
            # Force kill if still running
            if process_running $pid; then
                print_warning "Process $pid not responding. Force killing..."
                kill -KILL $pid
                sleep 1
                
                if process_running $pid; then
                    print_error "Failed to stop process $pid"
                else
                    print_success "Process $pid force stopped"
                fi
            fi
        else
            print_warning "Process $pid is not running"
        fi
    done
    
    # Clean up PID file
    if [ -f ".chatbot.pid" ]; then
        rm -f .chatbot.pid
        print_status "Cleaned up PID file"
    fi
    
    # Check if any Chatbot processes are still running
    REMAINING_PIDS=$(pgrep -f "python.*main.py" 2>/dev/null || echo "")
    if [ -n "$REMAINING_PIDS" ]; then
        print_warning "Some Chatbot processes are still running: $REMAINING_PIDS"
        return 1
    else
        print_success "All Chatbot processes stopped successfully"
        return 0
    fi
}

# Function to show help
show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help     Show this help message"
    echo "  -f, --force    Force kill all Chatbot processes"
    echo ""
    echo "Examples:"
    echo "  $0              # Stop gracefully"
    echo "  $0 --force      # Force stop all processes"
}

# Parse command line arguments
FORCE_KILL=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -f|--force)
            FORCE_KILL=true
            shift
            ;;
        *)
            print_error "Unknown option: $1"
            show_help
            exit 1
            ;;
    esac
done

# Force kill if requested
if [ "$FORCE_KILL" = true ]; then
    print_warning "Force killing all Chatbot processes..."
    pkill -f "python.*main.py" 2>/dev/null || true
    sleep 2
    
    # Double check
    REMAINING_PIDS=$(pgrep -f "python.*main.py" 2>/dev/null || echo "")
    if [ -n "$REMAINING_PIDS" ]; then
        print_warning "Some processes still running. Force killing with SIGKILL..."
        pkill -9 -f "python.*main.py" 2>/dev/null || true
    fi
    
    # Clean up PID file
    rm -f .chatbot.pid
    
    print_success "Force kill completed"
    exit 0
fi

# Run the stop function
stop_chatbot 