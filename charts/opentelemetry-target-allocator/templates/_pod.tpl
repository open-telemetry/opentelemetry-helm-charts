{{- define "helper.pod" -}}
serviceAccountName: {{ template "helper.targetAllocatorServiceAccountName" . }}
automountServiceAccountToken: false
{{- with .Values.podSecurityContext }}
securityContext:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .Values.priorityClassName }}
priorityClassName: {{ . | quote }}
{{- end }}
{{- with .Values.nodeSelector }}
nodeSelector:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .Values.affinity }}
affinity:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .Values.tolerations }}
tolerations:
  {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .Values.topologySpreadConstraints }}
topologySpreadConstraints:
  {{- toYaml . | nindent 2 }}
{{- end }}
containers:
  - name: targetallocator
    image: {{ template "helper.dockerImageName" . }}
    {{- with .Values.targetAllocator.securityContext }}
    securityContext:
      {{- toYaml . | nindent 6 }}
    {{- end }}
    ports:
      - containerPort: 8080
        name: http-port
    volumeMounts:
      {{- if or .Values.configMap.create .Values.configMap.existingName }}
      - name: config-volume
        mountPath: /conf/
      {{- end }}
      - mountPath: /var/run/secrets/kubernetes.io/serviceaccount
        name: serviceaccount-token
        readOnly: true
      {{- if .Values.extraVolumeMounts }}
      {{- toYaml .Values.extraVolumeMounts | nindent 6 }}
      {{- end }}
    env: # Workaround for https://github.com/open-telemetry/opentelemetry-operator/pull/3976
      - name: OTELCOL_NAMESPACE
        {{- with .Values.targetAllocator.config.collector_namespace }}
        value: {{ . }}
        {{- else }}
        valueFrom:
          fieldRef:
            fieldPath: metadata.namespace
        {{- end }}
      {{- with .Values.targetAllocator.extraEnvs }}
      {{- tpl (toYaml .) $ | nindent 6 }}
      {{- end }}
    {{- with .Values.targetAllocator.livenessProbe }}
    livenessProbe:
      {{- toYaml . | nindent 6 }}
    {{- end }}
    {{- with .Values.targetAllocator.readinessProbe }}
    readinessProbe:
      {{- toYaml . | nindent 6 }}
    {{- end }}
    {{- with .Values.targetAllocator.resources }}
    resources:
      {{- toYaml . | nindent 6 }}
    {{- end }}
volumes:
  {{- if or .Values.configMap.create .Values.configMap.existingName }}
  - name: config-volume
    configMap:
      name: {{ include "helper.targetAllocatorConfigMapName" . }}
      {{- $key := "targetallocator.yaml" -}}
      {{- if and .Values.configMap.existingName .Values.configMap.existingKey -}}
        {{- $key = .Values.configMap.existingKey -}}
      {{- end }}
      items:
        - key: {{ $key }}
          path: targetallocator.yaml
  {{- end }}
  - name: serviceaccount-token
    projected:
      defaultMode: 0444
      sources:
        - serviceAccountToken:
            path: token
        - configMap:
            name: kube-root-ca.crt
            items:
              - key: ca.crt
                path: ca.crt
        - downwardAPI:
            items:
              - path: namespace
                fieldRef:
                  apiVersion: v1
                  fieldPath: metadata.namespace
  {{- if .Values.extraVolumes }}
  {{- toYaml .Values.extraVolumes | nindent 2 }}
  {{- end }}
  {{- end }}