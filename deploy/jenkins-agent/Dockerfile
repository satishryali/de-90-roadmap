FROM redgate/flyway:13.14.0@sha256:e0631903e07f70a9e4fa841919ff41770f67d78675180d913fc9c7c05d5f8edf AS flyway

FROM jenkins/inbound-agent:latest-jdk21@sha256:2e9657263a6eec5c87f7230e039f4105fc2b61d93e80e2f300a74ca50f79d3a2
COPY --from=flyway /flyway /opt/flyway
ENV PATH="/opt/flyway:${PATH}"
