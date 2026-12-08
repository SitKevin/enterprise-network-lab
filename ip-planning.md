# IP / VLAN Planning

## Subnet

| Zone | VLAN | Tên | Network | Mask | Gateway | Cấp IP | Ghi chú |
|---|---|---|---|---|---|---|---|
| OUTSIDE | — | WAN | ISP/EVE Cloud | — | — | DHCP | FW01 port1, NAT ra internet |
| INSIDE | — | Transit FW↔Core | 10.1.0.0/29 | 255.255.255.248 | — | Tĩnh | FW .1, CSW01 .2 (static 2 đầu) |
| INSIDE | 10 | OFFICE | 10.10.10.0/29 | 255.255.255.248 | .1 | DHCP (relay) | DNS 10.30.30.2 |
| INSIDE | 20 | GUEST | 10.11.10.0/29 | 255.255.255.248 | .1 | DHCP (relay) | DNS 8.8.8.8; chặn nội bộ bằng ACL |
| INSIDE | 30 | LAB (OSPF) | 10.12.10.0/29 | 255.255.255.248 | .1 (CSW02) | Tĩnh | Demo OSPF |
| INSIDE | 99 | MGMT | 10.99.99.0/24 | 255.255.255.0 | .1 | Tĩnh | Quản lý switch, SSH |
| INSIDE | — | Transit OSPF | 10.2.0.0/30 | 255.255.255.252 | — | Tĩnh | CSW01 .1, CSW02 .2 |
| SERVER | — | SERVER | 10.30.30.0/29 | 255.255.255.248 | .1 | Tĩnh | FW01 port3 là gateway |
| SOC | — | SIEM | 192.168.196.50 | 255.255.255.0 | .2 | Tĩnh | Wazuh (VMware NAT, xem README) |

## IP từng thiết bị

| Thiết bị | Interface | IP | Gateway | Zone/VLAN | Mô tả |
|---|---|---|---|---|---|
| FW01 | port1 | DHCP | ISP | WAN | NAT ra internet |
| FW01 | port2 | 10.1.0.1/29 | — | INSIDE | Nối core (transit) |
| FW01 | port3 | 10.30.30.1/29 | — | SERVER | Gateway zone Server |
| CSW01 | e0/0 (routed) | 10.1.0.2/29 | 10.1.0.1 | INSIDE | Static default lên FW |
| CSW01 | e1/1 (routed) | 10.2.0.1/30 | — | OSPF | Nối CSW02 |
| CSW01 | Vlan10 | 10.10.10.1/29 | — | VLAN10 | SVI + ip helper 10.30.30.2 |
| CSW01 | Vlan20 | 10.11.10.1/29 | — | VLAN20 | SVI + ip helper 10.30.30.2 |
| CSW01 | Vlan99 | 10.99.99.1/24 | — | VLAN99 | SVI MGMT |
| CSW02 | e0/0 (routed) | 10.2.0.2/30 | — | OSPF | Nối CSW01 |
| CSW02 | Vlan30 | 10.12.10.1/29 | — | VLAN30 | SVI gateway |
| ASW01 | Vlan99 | 10.99.99.2/24 | 10.99.99.1 | VLAN99 | IP quản lý |
| ASW02 | Vlan99 | 10.99.99.3/24 | 10.99.99.1 | VLAN99 | IP quản lý |
| SRV01 | NIC | 10.30.30.2/29 | 10.30.30.1 | SERVER | AD/DNS/DHCP/File |
| WAZUH01 | eth0 | 192.168.196.50/24 | 192.168.196.2 | SOC | Wazuh SIEM |
| ADMIN | NIC | 10.99.99.10/24 | 10.99.99.1 | VLAN99 | Máy quản trị |
| PC01 | NIC | DHCP 10.10.10.2–.6 | 10.10.10.1 | VLAN10 | Office |
| PC02 | NIC | DHCP 10.11.10.2–.6 | 10.11.10.1 | VLAN20 | Guest |
| PC03 | NIC | 10.12.10.2/29 (tĩnh) | 10.12.10.1 | VLAN30 | Demo OSPF |
| KALI01 | eth0 | DHCP (VMware NAT) | 192.168.196.2 | WAN | Máy tấn công từ ngoài (Internet) |
| KALI01 | eth1 | 10.10.10.3/29 (DHCP relay) | 10.10.10.1 | VLAN10 | Máy tấn công nội bộ (bắc cầu vào Office) |
