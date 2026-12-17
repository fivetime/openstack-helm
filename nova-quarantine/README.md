# nova-quarantine

Returns Nova compute services to work after a reboot or a fence, because Nova
may have evacuated the host's guests in the meantime:

- an agent on every compute reports the host in its `ComputeQuarantine` and,
  where the driver has a gate, writes the token that lets nova-compute start;
- the controller compares the report with Nova, Neutron, Cinder, Ceph and,
  where it is deployed, Masakari. A host that cannot be proven safe stays out
  of service.

An agent can report but not decide: it has no access to the status, and a
ValidatingAdmissionPolicy keeps it to the object of its own driver and node.

Install one release for each driver. `values-incus.yaml` has what every Incus
deployment shares:

    helm install nova-quarantine-incus . -n openstack \
      -f values-incus.yaml -f site.yaml
    kubectl get computequarantines

Required besides: `image`, `keystoneSecret` (a Secret with the `OS_*` variables
of an administrator), `controller.nodeSelector` (nodes without tenant workload)
and, where they differ from the defaults, `novaHostFormat` and `reportInterval`
(Nova's `report_interval`). Without `ceph` and the settings of the plugin a
host with evacuated guests is refused.

- `mode: observe`, the default, publishes decisions and changes nothing.
  `mode: act` returns hosts to service. Never run two controllers in `act` for
  one compute service, also not one of nova-incus-admission.
- Helm installs the CRD once and never upgrades it. Apply `crds/` by hand
  before an upgrade that changes it: an old one silently drops new fields.
- Not tested yet: a power cut, a real Masakari, and a driver without a gate on
  a real host. Do not use `act` for such a driver.
