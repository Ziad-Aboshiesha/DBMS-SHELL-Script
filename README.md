# Simple Bash DBMS

A terminal-based Database Management System (DBMS) implemented using **Bash shell scripting**. This project demonstrates how to manage databases and tables directly from the command line with simple commands.

## Features

- Create, list, connect, and drop databases
- Create, list, connect, and drop tables
- Insert, update, delete, and select rows
- Enforce primary key uniqueness
- Support for simple data types: int and string
- Select all or select by condition
- Nicely formatted table output for readability

## File Structure

- `dbms.sh` : Main script file containing all DBMS logic
- `.meta` folders : Hidden folders storing metadata for each database

## Usage

Clone the repository, make the script executable, and run it:

```bash
git clone 
cd "DBMS-SHELL Script"
chmod +x dbms.sh
./dbms.sh
