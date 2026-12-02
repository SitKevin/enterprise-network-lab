# FortiGate FW01 — Thiết kế

> File backup `.conf` của FortiGate **không** được đưa vào repo vì chứa hash mật khẩu admin và private key. Dưới đây là mô tả cấu hình (không chứa secret). Muốn kèm backup thì export từ FW rồi xóa các dòng `set passwd ENC...`, `set private-key`, `set ca ...` trước khi commit.

## Interface / Zone

| Interface | Alias | IP | Role | Zone logic |
|---|---|---|---|---|
| port1 | WAN | DHCP | wan | OUTSIDE |
| port2 | LAN-TRANSIT | 10.1.0.1/29 | lan | INSIDE |
| port3 | SERVER | 10.30.30.1/29 | lan | SERVER |

## Route

- Static tổng hợp: `10.0.0.0/8 → 10.1.0.2` (port2) — gom 3 route nội bộ thành 1 (giới hạn trial 3 route).
- Default: `0.0.0.0/0` nhận qua DHCP trên port1.

## Address object

| Tên | Giá trị |
|---|---|
| OFFICE | 10.10.10.0/29 |
| GUEST | 10.11.10.0/29 |
| MGMT | 10.99.99.0/24 |
| Gateway_Guest | 10.11.10.1/32 |
| LAB30 | 10.12.10.0/29 |
| SRV01 | 10.30.30.2/32 |

## Custom service

| Tên | Port |
|---|---|
| RPC-DYNAMIC | TCP 49152–65535 |
| Wazuh-Agent | TCP 1514–1515 |

## Policy (3 policy — gộp từ thiết kế 7 policy do giới hạn trial)

| # | Tên | Src | Dst | Service | NAT | Profile |
|---|---|---|---|---|---|---|
| 1 | LAN-TO-INTERNET | OFFICE, GUEST, LAB30 | all | HTTP, HTTPS, DNS, ALL_ICMP | ✔ | WebFilter, AppCtrl, IPS, cert-inspect |
| 2 | LAN-TO-SERVER | OFFICE, MGMT, Gateway_Guest | SRV01 | DHCP, DNS, LDAP, KERBEROS, SMB, DCE-RPC, RPC-DYNAMIC, NTP, RDP, ALL_ICMP | ✘ | — |
| 3 | SERVER-TO-INTERNET | SRV01 | all | HTTP, HTTPS, DNS, ALL_ICMP, NTP, Wazuh-Agent | ✔ | WebFilter, AppCtrl, IPS, cert-inspect |
| 0 | Implicit Deny | all | all | ALL | — | Log |

## Security profile

- **IPS**: profile `default`.
- **Web Filter** `WF-LAB`: Static URL Filter chặn `*facebook.com` (category-based cần license).
- **Application Control** `APP-LAB`: chặn nhóm **P2P** và **Proxy**, các nhóm khác Monitor.
- **SSL**: `certificate-inspection` (đọc SNI, không giải mã nội dung).

## Logging

- Syslog → Wazuh `192.168.196.50` UDP 514.

## Hạn chế trial

1 CPU, 2 GB RAM, tối đa 3 interface / 3 policy / 3 route. Signature IPS/AppControl là bản cũ (không cập nhật FortiGuard).
