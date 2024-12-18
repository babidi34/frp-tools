FRP Tools
=========

This repository contains tools to simplify the setup and configuration of **FRP (Fast Reverse Proxy)** for both client and server sides. These scripts are designed to make it easy to install, configure, and manage FRP for exposing services like SSH, HTTP, and HTTPS across NAT.

Features
--------

- **Client Script**:
  - Downloads and installs the FRP client binary.
  - Configures default or custom ports for exposing services (SSH, HTTP, HTTPS).
  - Creates a `systemd` service for automatic management.
  - Interactive prompts with sensible defaults for quick setup.

- **Server Script** (upcoming):
  - Automates the installation and configuration of the FRP server.
  - Secures the server with tokens and logging.

Requirements
------------

- A Linux environment (Debian/Ubuntu/CentOS or similar).
- Basic privileges (`sudo`) to install and manage system services.
- For the server: A machine with a public IP address.

How to Use
----------

### Client Setup

1. Clone the repository:
   ```
   git clone https://gitlab.com/babidi34/frp-tools.git
   cd frp-tools
   ```

2. Make the client script executable:
   ```
   chmod +x setup_frp_client.sh
   ```

3. Run the client script:
   ```
   sudo ./setup_frp_client.sh
   ```

4. Follow the interactive prompts to configure:
   - Enter the server's IP address or domain.
   - Enter the token shared with the server.
   - Choose which services to expose and provide ports (or use defaults).

5. The script will:
   - Install the FRP client.
   - Generate a configuration file.
   - Create and enable a `systemd` service for FRP.

6. Start or restart the FRP client service:
   ```
   sudo systemctl start frpc
   ```

### Server Setup (Upcoming)

A script for automating the installation and configuration of the FRP server will be added soon.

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

### Server Configuration (Example)

A basic FRP server configuration (`frps.ini`):

```
[common]
bind_port = 7000
token = your_secure_token
dashboard_port = 7500
dashboard_user = admin
dashboard_pwd = password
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

