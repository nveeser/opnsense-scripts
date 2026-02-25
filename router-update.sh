
CFG_IN=n100.xml
CFG_CANONICAL=canonical.xml
CFG_PROPS=working.props
CFG_OUT=lenovo.xml

echo "Canonicalize ${CFG_IN} > ${CFG_CANONICAL}"
yq -px -ox "${CFG_IN}" > "${CFG_CANONICAL}"
echo "Create ${CFG_PROPS}"
yq -px -op "${CFG_CANONICAL}" > "${CFG_PROPS}"

EXPS=(
	'.opnsense.dhcpd.lan.enable = "0"'
	'.opnsense.dhcpd.opt1.enable = "0"'
	'.opnsense.dhcpd.opt2.enable = "0"'
	'.opnsense.dhcpd.opt4.enable = "0"'
	'.opnsense.dhcpd.opt9.enable = "0"'
	'.opnsense.interfaces.lan.descr = "EN0_LAN_101U"'
	'.opnsense.interfaces.lan.if = "mlxen0"'
	'.opnsense.interfaces.lan.ipaddr = "10.1.0.2"'
	'.opnsense.interfaces.opt1.descr = "EN0_LAN_100"'
	'.opnsense.interfaces.opt1.if = "mlxen0_vlan100"'
	'.opnsense.interfaces.opt1.ipaddr = "10.0.0.2"'
	'.opnsense.interfaces.opt2.descr = "EN0_LAN_110"'
	'.opnsense.interfaces.opt2.if = "mlxen0_vlan110"'
	'.opnsense.interfaces.opt2.ipaddr = "10.10.0.2"'
	'.opnsense.interfaces.opt3.descr = "EN0_LAN_1030"'
	'.opnsense.interfaces.opt3.if = "mlxen0_vlan1030"'
	'.opnsense.interfaces.opt3.ipaddr = "10.0.100.2"'
	'.opnsense.interfaces.opt4.descr = "EN0_LAN_150"'
	'.opnsense.interfaces.opt4.if = "mlxen0_vlan150"'
	'.opnsense.interfaces.opt4.ipaddr = "10.50.0.2"'
	'.opnsense.interfaces.opt6.descr = "VPN_WG_0"'
	'.opnsense.interfaces.opt6.if = "wg0"'
	'.opnsense.interfaces.opt9.descr = "EN0_LAN_180"'
	'.opnsense.interfaces.opt9.if = "mlxen0_vlan180"'
	'.opnsense.interfaces.opt9.ipaddr = "10.80.0.2"'
	'.opnsense.interfaces.wan.descr = "EN1_WAN"'
	'.opnsense.interfaces.wan.if = "mlxen1"' 
	'.opnsense.interfaces.wireguard.descr = "WireGuard (Group)"'
	'.opnsense.interfaces.wireguard.if = "wireguard"'
	'.opnsense.OPNsense.DynDNS.general.enabled = "0"'
	'.opnsense.OPNsense.MDNSRepeater.enabled = "0"'
	'.opnsense.system.hostname = "vent-lenovo"'
	'.opnsense.virtualip.vip.0.advskew = "200"'
	'.opnsense.virtualip.vip.1.advskew = "200"'
	'.opnsense.vlans.vlan.0.if = "mlxen0"'
	'.opnsense.vlans.vlan.0.vlanif = "mlxen0_vlan100"'
	'.opnsense.vlans.vlan.1.if = "mlxen0"'
	'.opnsense.vlans.vlan.1.vlanif = "mlxen0_vlan150"'
	'.opnsense.vlans.vlan.2.if = "mlxen0"'
	'.opnsense.vlans.vlan.2.vlanif = "mlxen0_vlan110"'
	'.opnsense.vlans.vlan.3.if = "mlxen0"'
	'.opnsense.vlans.vlan.3.vlanif = "mlxen0_vlan1030"'
	'.opnsense.vlans.vlan.4.if = "mlxen0"'
	'.opnsense.vlans.vlan.4.vlanif = "mlxen0_vlan180"'

)

for expr in "${EXPS[@]}"; do 
	echo "Expr:" "${expr}"
	yq -pp -op -i "${expr}" ${CFG_PROPS}
done

echo "Add em0 as opt10"
cat >> "${CFG_PROPS}" <<EOF
opnsense.interfaces.opt10.if = em0
opnsense.interfaces.opt10.descr = MGMT
opnsense.interfaces.opt10.enable = 1
opnsense.interfaces.opt10.spoofmac =
opnsense.interfaces.opt10.ipaddr = 10.10.0.22
opnsense.interfaces.opt10.subnet = 16
EOF

echo "Update Tunables for Mellenox"
cat >> "${CFG_PROPS}" <<EOF
opnsense.sysctl.item.0.tunable = mlx4en_load
opnsense.sysctl.item.0.value = YES
opnsense.sysctl.item.1.tunable = mlx4_load
opnsense.sysctl.item.1.value = YES
EOF

echo "Write ${CFG_OUT}"
yq -pp -ox "${CFG_PROPS}" > "${CFG_OUT}"


rm "${CFG_PROPS}"
rm "${CFG_CANONICAL}"
