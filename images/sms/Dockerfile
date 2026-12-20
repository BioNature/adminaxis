# Runs the SMS script uploaded when the SMS module is initialized
# (sms/README.md: the AdminAxis SMS script standard). The image holds only
# Python 3 with the libraries scripts may use and the runner; the script
# itself comes from the Control Plane with every call (kubectl exec), so
# nothing in the image depends on the gateway.
# Built in GitHub Actions with every release and shipped as an image archive
# that the installer imports straight into k3s – no external registry.
FROM docker.io/library/alpine:3.25

RUN apk add --no-cache python3 py3-requests py3-pycryptodome

COPY --chmod=0755 run-sms.py /opt/adminaxis/run-sms.py

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONIOENCODING=utf-8 LANG=C.UTF-8
# nobody: the pod runs without any privileges.
USER 65534:65534
# The pod only waits; the work is done by "kubectl exec … run-sms.py".
CMD ["sleep", "infinity"]
