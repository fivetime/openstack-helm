{{/*
What sets the provider agents of a pod when the OVN agent has a Deployment
of its own (manifests.deployment_ovn_agent): the OVN agent pods run only
ovn, and the driver agent pods everything else that
conf.octavia.driver_agent.enabled_provider_agents names. Read from
octavia.conf.d, which comes after octavia.conf.
*/}}
{{- define "octavia.ovn_agent.conf" -}}
[driver_agent]
enabled_provider_agents = ovn
[ovn]
agent_ready_file = {{ .Values.pod.ovn_agent.ready_file }}
{{- end -}}

{{- define "octavia.driver_agent.other_agents_conf" -}}
{{- $agents := ((.Values.conf.octavia.driver_agent | default dict).enabled_provider_agents) | default list -}}
{{- if not (kindIs "slice" $agents) -}}
{{- $agents = splitList "," (toString $agents) -}}
{{- end -}}
{{- $others := list -}}
{{- range $agent := $agents -}}
{{- $name := trim (toString $agent) -}}
{{- if and $name (ne $name "ovn") -}}
{{- $others = append $others $name -}}
{{- end -}}
{{- end -}}
[driver_agent]
enabled_provider_agents = {{ join "," $others }}
{{- end -}}
