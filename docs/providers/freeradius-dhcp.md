# FreeRADIUS DHCP provider

The `freeradius-dhcp` profile is a placeholder for ISP/subscriber-management designs where DHCP allocation is tightly coupled to RADIUS/SQL/LDAP/REST policies.

Use this when DHCP decisions depend on:

- subscriber identity,
- Option 82 / circuit ID,
- customer profile databases,
- dynamic access policies,
- AAA accounting workflows.

For normal enterprise LAN/campus DHCP, ISC Kea is simpler and recommended.
