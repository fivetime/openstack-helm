# Nova Incus admission

After a boot, the nova-compute of an Incus compute waits for a token that names
this boot, because Nova may have evacuated the host's guests in the meantime.
This chart gives that token from the control plane:

- an agent on every Incus compute reports the host in its `IncusHostAdmission`
  and writes the token once the controller has admitted that boot;
- the controller compares the report with Nova, Cinder, Ceph and, where it is
  deployed, Masakari. A host that cannot be proven safe keeps waiting.

An agent can report but not decide: it has no access to the status, and a
ValidatingAdmissionPolicy keeps it to the object of its own node.

`mode: observe`, the default, publishes decisions and changes nothing.
`mode: act` returns hosts to service.

    kubectl get incushostadmissions

Required values: `image`, `keystoneSecret` (a Secret with the `OS_*` variables
of an administrator) and, if the Nova host names differ from the node names,
`novaHostFormat`. Without `idmapRegistry` and `ceph` a host with evacuated
guests is refused. Installing the chart does not change the Nova release.
