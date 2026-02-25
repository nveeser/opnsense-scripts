CFG_IN=n100.xml


yq -px -oj n100.xml > tmp.json

yq -i '.opnsense.OPNsense.wireguard | {
	 "peers": .client.clients.client, 
	 "servers": .server.servers.server
	}' tmp.json
yq -i 'with(.peers; . |= array_to_map | to_entries)' tmp.json
yq -i 'with(.peers; . |= with_entries(.key = .value.+@uuid))' tmp.json
yq -i 'with(.peers[]; . |= {
	        "peername": .name | split("-") | join("_") | upcase,
			"description": .name,
			"allowedips": .tunneladdress | split(","),
			"pubkey": .pubkey
		})' tmp.json
yq -i 'with(.servers; . |= (array_to_map | to_entries))' tmp.json
yq -i 'with(.servers[]; . |= ({
			"if": "wg\(.key)", 
			"port": .value.port, 
			"description": .value.name, 
			"address": .value.tunneladdress,
			"privkey": .value.privkey,
			"peers": .value.peers | split(",") 
	    }))' tmp.json
yq -i '.peers as $map | with(.servers[].peers[]; . |= $map[.]) | del(.peers)' tmp.json

yq -r e '
  .servers[] | . as $s | (
  (
    "set interfaces wireguard " + $s.if + " address " + .address,
    "set interfaces wireguard " + $s.if + " description " + .description,
    "set interfaces wireguard " + $s.if + " port " + .port,
    "set interfaces wireguard " + $s.if + " private-key " + .privkey,
    ""
  ),(
    $s.peers[] | ( 
    "set interfaces wireguard " + $s.if + " peer " + .peername + " public-key " + .pubkey,
    "set interfaces wireguard " + $s.if + " peer " + .peername + " allowed-ips " + .allowedips[0],
    "set interfaces wireguard " + $s.if + " peer " + .peername + " description " + .description,
    ""   
     )
  ))
' tmp.json


set input filter rule 60 action 'jump'
set input filter rule 60 destination port '161'
set input filter rule 60 jump-target 'VY_MGMT'
set input filter rule 60 protocol 'udp'

set firewall ipv4 input filter rule 20 action accept
set firewall ipv4 input filter rule 20 description WireGuard_IN
set firewall ipv4 input filter rule 20 destination port 51820
set firewall ipv4 input filter rule 20 log enable
set firewall ipv4 input filter rule 20 protocol udp

