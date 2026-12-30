# Accessing a Router Web Interface Without DHCP on NixOS

When a router's DHCP server is disabled or misconfigured, your PC won't automatically receive an IP address or default gateway over Ethernet. To reach the router's admin page anyway, you can manually assign a temporary static IP on your PC, discover the router's actual IP address on the local wire, and restore normal network management once you're done.

## Check the Physical Link and Interface Name

First, verify that your Ethernet cable is plugged into a LAN port on the router (not the WAN/Internet port) and confirm your PC detects an active link:
```bash
ip link
```
Look for your Ethernet interface (for example, enp0s31f6) and verify it shows LOWER_UP and state UP.

## Temporarily Pause NetworkManager on the Interface

If NetworkManager is actively managing the port, it will quickly remove any manual IP you assign when DHCP fails. Pause management on that specific interface while troubleshooting:
```bash
sudo nmcli device set <iface> managed no
```

## Assign a Temporary Static IP

Give your Ethernet interface a temporary IP address in the expected subnet so the OS knows how to route packets out that port:
```bash
sudo ip addr add 10.33.70.165/24 dev <iface>
sudo ip route add default via 10.33.70.164 dev <iface>
```

## Discover the Router's Actual IP Address

If the old IP doesn't respond to ping, the router may have reset to a different subnet (such as 192.168.0.0/24 or 192.168.1.0/24).
• Passive check (tcpdump): Listen to broadcast traffic on the wire to spot active subnets or gateway requests:
```bash
nix-shell -p tcpdump --run "sudo tcpdump -i <iface> -nn -c 10"
```

• Active ARP scan (arp-scan): Isolate the router (plugging only your PC into a router LAN port) and scan common private subnets using `--arpspa=0.0.0.0` so ARP probes work across subnets:
```bash
nix-shell -p arp-scan --run "sudo arp-scan --interface=<iface> --arpspa=0.0.0.0 10.33.70.0/24 192.168.0.0/24 192.168.1.0/24"
```
Once arp-scan reports the router's IP address, make sure your PC has an IP in that same /24 subnet, then open http://<router-ip>/ in your browser.

## Clean Up and Restore Automatic Networking

After configuring the router (and re-enabling DHCP), flush the temporary IP addresses and hand the interface back to NetworkManager:
```bash
sudo ip addr flush dev <iface>
sudo nmcli device set <iface> managed yes
```
