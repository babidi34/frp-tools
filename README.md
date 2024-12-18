FRP Tools
=========

This repository contains tools to simplify the setup and configuration of **FRP (Fast Reverse Proxy)** for both client and server sides. These scripts are designed to make it easy to install, configure, and manage FRP for exposing services like SSH, HTTP, and HTTPS across NAT.

Features
--------

- **Client Script** (`setup_frp_client.sh`):
  - Downloads and installs the FRP client binary.
  - Configures default or custom ports for exposing services (SSH, HTTP, HTTPS).
  - Creates a `systemd` service for automatic management.
  - Interactive prompts with sensible defaults for quick setup.

- **Server Script** (`setup_frp_server.sh`):
  - Downloads and installs the FRP server binary.
  - Creates a secure token using OpenSSL for authentication.
  - Configures a dashboard for monitoring.
  - Sets up logging with appropriate file permissions.
  - Interactive prompt to define the allowed port range (default: 6000-6100).

Prerequisites
-------------

### Client:
- A Linux environment (Debian/Ubuntu/CentOS or similar).
- Basic privileges (`sudo`) to install and manage system services.

### Server:
- A Linux environment (Debian/Ubuntu/CentOS or similar) with a public IP address.
- OpenSSL installed for token generation.
- Basic privileges (`sudo`) to install and manage system services.

How to Use
----------

### Server Setup

1. Clone the repository:
   ```bash
   git clone https://gitlab.com/babidi34/frp-tools.git
   cd frp-tools
   ```

2. Make the server script executable:
   ```bash
   chmod +x setup_frp_server.sh
   ```

3. Run the server script:
   ```bash
   sudo ./setup_frp_server.sh
   ```

4. Follow the interactive prompts to:
   - Generate a secure token.
   - Configure the allowed port range (default: 6000-6100).

5. The script will:
   - Install the FRP server.
   - Configure logging and permissions.
   - Create and enable a `systemd` service for FRP Server.

6. At the end, the script will display:
   - The generated token.
   - The allowed port range.
   - The public IP address of the server.

### Client Setup

1. Clone the repository:
   ```bash
   git clone https://gitlab.com/babidi34/frp-tools.git
   cd frp-tools
   ```

2. Make the client script executable:
   ```bash
   chmod +x setup_frp_client.sh
   ```

3. Run the client script:
   ```bash
   sudo ./setup_frp_client.sh
   ```

4. Follow the interactive prompts to:
   - Enter the server's IP address and token (provided by the server admin).
   - Choose which services (SSH, HTTP, HTTPS) to expose and configure their ports (or use defaults).

5. The script will:
   - Install the FRP client.
   - Generate a configuration file.
   - Create and enable a `systemd` service for FRP Client.

6. Start or restart the FRP client service:
   ```bash
   sudo systemctl start frpc
   ```

Example Configuration
---------------------

### Client Configuration (`/etc/frp/frpc.ini`)

```
[common]
server_addr = 51.44.123.121
server_port = 7000
token = your_secure_token

[ssh]
type = tcp
local_ip = 127.0.0.1
local_port = 22
remote_port = 6000

[http]
type = tcp
local_ip = 127.0.0.1
local_port = 80
remote_port = 6001

[https]
type = tcp
local_ip = 127.0.0.1
local_port = 443
remote_port = 6002
```

### Server Configuration (`/etc/frp/frps.ini`)

```
[common]
bind_port = 7000
token = your_secure_token
dashboard_port = 7500
dashboard_user = admin
dashboard_pwd = change-it
log_file = /var/log/frps.log
log_level = info
allow_ports = 6000-6100
```

Contributions
-------------

Contributions are welcome! Feel free to open issues or submit merge requests to improve these scripts or add new features.

License
-------

This project is licensed under the MIT License. See the `LICENSE` file for details.

Acknowledgments
---------------

- [FRP GitHub Repository](https://github.com/fatedier/frp)
- Open-source community for inspiration and tools.
