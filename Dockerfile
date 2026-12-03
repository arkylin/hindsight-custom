# syntax=docker/dockerfile:1.7
ARG HINDSIGHT_IMAGE=ghcr.io/vectorize-io/hindsight-api:latest-slim
FROM ${HINDSIGHT_IMAGE}

COPY upstream/hindsight-extensions/static-keys-tenant/hindsight_ext_static_keys_tenant /app/extensions/hindsight_ext_static_keys_tenant
COPY upstream/hindsight-extensions/bank-llm-routing/hindsight_ext_bank_llm_routing /app/extensions/hindsight_ext_bank_llm_routing
ENV PYTHONPATH=/app/extensions

RUN /app/api/.venv/bin/python -c "import hindsight_ext_static_keys_tenant, hindsight_ext_bank_llm_routing"

# Slim is the core-only tag: remote embeddings/reranking only. Fail the build
# if a heavy local ML runtime leaked into the base image. onnxruntime is
# tolerated: the upstream -slim base ships it since v1.3.0 and it stays unused
# without any local model files (torch / sentence-transformers / flashrank are
# the multi-GB offenders that must not appear).
RUN /app/api/.venv/bin/python -c "import importlib.util as u; bad=[n for n in ('torch','sentence_transformers','flashrank') if u.find_spec(n)]; assert not bad, f'local ML leaked into slim image: {bad}'; print('Slim core-only dependency boundary ok')"
