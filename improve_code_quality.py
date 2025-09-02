#!/usr/bin/env python3
"""
Code Quality Improvement Script

This script automatically improves code quality by:
1. Replacing print statements with proper logging
2. Fixing bare exception handling
3. Adding missing imports for new infrastructure
"""

import os
import re
from pathlib import Path
from typing import List, Dict, Any, Optional
import logging

# Setup basic logging for the script itself
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class CodeImprover:
    """Main class for improving code quality"""
    
    def __init__(self, root_dir: str):
        self.root_dir = Path(root_dir)
        self.stats = {
            'files_processed': 0,
            'print_statements_replaced': 0,
            'bare_exceptions_fixed': 0,
            'imports_added': 0,
            'errors': 0
        }
    
    def process_directory(self) -> Dict[str, int]:
        """Process all Python files in the directory"""
        logger.info(f"Processing directory: {self.root_dir}")
        
        # Find all Python files
        python_files = list(self.root_dir.rglob("*.py"))
        logger.info(f"Found {len(python_files)} Python files")
        
        for file_path in python_files:
            try:
                self._process_file(file_path)
                self.stats['files_processed'] += 1
            except Exception as e:
                logger.error(f"Error processing {file_path}: {e}")
                self.stats['errors'] += 1
        
        return self.stats
    
    def _process_file(self, file_path: Path) -> None:
        """Process a single Python file"""
        logger.debug(f"Processing: {file_path}")
        
        # Read file content
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        
        # Apply improvements
        content = self._replace_print_statements(content, file_path)
        content = self._fix_bare_exceptions(content, file_path)
        content = self._add_missing_imports(content, file_path)
        
        # Write back if changes were made
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            logger.info(f"Updated: {file_path}")
    
    def _replace_print_statements(self, content: str, file_path: Path) -> str:
        """Replace print statements with logging"""
        lines = content.split('\n')
        new_lines = []
        
        for i, line in enumerate(lines):
            new_line = self._convert_print_to_logger(line, file_path)
            if new_line != line:
                self.stats['print_statements_replaced'] += 1
            new_lines.append(new_line)
        
        return '\n'.join(new_lines)
    
    def _convert_print_to_logger(self, line: str, file_path: Path) -> str:
        """Convert a print statement to logging"""
        # Skip if already has logging
        if 'logging' in line or 'logger' in line:
            return line
        
        # Match print statements
        print_pattern = r'^\s*print\s*\((.*)\)\s*$'
        match = re.match(print_pattern, line)
        
        if match:
            content = match.group(1)
            indent = len(line) - len(line.lstrip())
            indent_str = ' ' * indent
            
            # Determine log level based on content
            if any(word in content.lower() for word in ['error', 'exception', 'fail', 'critical']):
                log_level = 'error'
            elif any(word in content.lower() for word in ['warning', 'warn']):
                log_level = 'warning'
            elif any(word in content.lower() for word in ['debug', 'trace']):
                log_level = 'debug'
            else:
                log_level = 'info'
            
            # Convert to logging
            if content.startswith('"') or content.startswith("'"):
                # Simple string
                return f'{indent_str}logger.{log_level}({content})'
            else:
                # Complex expression
                return f'{indent_str}logger.{log_level}(f"{content}")'
        
        return line
    
    def _fix_bare_exceptions(self, content: str, file_path: Path) -> str:
        """Fix bare exception handling"""
        lines = content.split('\n')
        new_lines = []
        
        for i, line in enumerate(lines):
            new_line = self._convert_bare_except(line)
            if new_line != line:
                self.stats['bare_exceptions_fixed'] += 1
            new_lines.append(new_line)
        
        return '\n'.join(new_lines)
    
    def _convert_bare_except(self, line: str) -> str:
        """Convert bare except to specific exception"""
        # Match bare except statements
        bare_except_pattern = r'^\s*except\s*:\s*$'
        match = re.match(bare_except_pattern, line)
        
        if match:
            indent = len(line) - len(line.lstrip())
            indent_str = ' ' * indent
            return f'{indent_str}except Exception as e:'
        
        return line
    
    def _add_missing_imports(self, content: str, file_path: Path) -> str:
        """Add missing imports for new infrastructure"""
        lines = content.split('\n')
        
        # Check if file needs infrastructure imports
        needs_logger = 'logger' in content and 'from core.utils.logger import' not in content
        needs_error_handler = 'error_handler' in content and 'from core.utils.error_handler import' not in content
        needs_config = 'get_config' in content and 'from core.config.app_config import' not in content
        
        # Find the last import statement
        last_import_index = -1
        for i, line in enumerate(lines):
            if line.strip().startswith('import ') or line.strip().startswith('from '):
                last_import_index = i
        
        # Add missing imports
        new_imports = []
        if needs_logger:
            new_imports.append('from core.utils.logger import get_logger')
        if needs_error_handler:
            new_imports.append('from core.utils.error_handler import error_handler, handle_errors')
        if needs_config:
            new_imports.append('from core.config.app_config import get_config')
        
        if new_imports:
            # Insert after the last import
            insert_index = last_import_index + 1
            lines.insert(insert_index, '')
            for import_line in new_imports:
                lines.insert(insert_index + 1, import_line)
                self.stats['imports_added'] += 1
        
        return '\n'.join(lines)

def main():
    """Main function"""
    print("🧪 Starting Code Quality Improvements...")
    
    # Create improver
    improver = CodeImprover('.')
    
    # Process files
    stats = improver.process_directory()
    
    # Print results
    print("Code quality improvement completed!")
    print(f"Files processed: {stats['files_processed']}")
    print(f"Print statements replaced: {stats['print_statements_replaced']}")
    print(f"Bare exceptions fixed: {stats['bare_exceptions_fixed']}")
    print(f"Imports added: {stats['imports_added']}")
    print(f"Errors: {stats['errors']}")

if __name__ == '__main__':
    main() 