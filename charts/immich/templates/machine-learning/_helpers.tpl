{{/*
Worker (machine-learning) component labels - selector labels (immutable, no version)
*/}}
{{- define "immich.worker.selectorLabels" -}}
app.kubernetes.io/name: immich
app.kubernetes.io/component: worker
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/part-of: immich
{{- end -}}

{{/*
Worker (machine-learning) component labels - pod labels (with version)
*/}}
{{- define "immich.worker.podLabels" -}}
{{ include "immich.worker.selectorLabels" . }}
app.kubernetes.io/version: {{ .Values.machineLearning.image.tag | quote }}
{{- end -}}

{{- define "immich.worker.objectLabels" -}}
{{ include "immich.worker.podLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ include "immich.chartName" . }}
{{- end -}}
{{/*
The ML container moves off port 3003 when the animals sidecar takes it over
*/}}
{{- define "immich.worker.port" -}}
{{- if .Values.machineLearning.animals.enabled -}}
{{ .Values.machineLearning.animals.upstreamPort }}
{{- else -}}
3003
{{- end -}}
{{- end -}}

{{- define "immich.worker.portName" -}}
{{- if .Values.machineLearning.animals.enabled -}}
ml
{{- else -}}
http
{{- end -}}
{{- end -}}
