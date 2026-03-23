# as-1.ai — Application Task Library

## Overview

This directory contains Skyvern automation tasks and workflows for the
**as-1.ai** web application.

## Application Details

| Property | Value |
|----------|-------|
| **Base URL** | `https://as-1.ai` (from `AS1AI_BASE_URL` env var) |
| **Authentication** | Username/password login |
| **Credentials** | `AS1AI_USERNAME` / `AS1AI_PASSWORD` env vars |

## Directory Structure

```
as-1-ai/
├── README.md           # This file
├── tasks/              # Atomic, independently runnable task YAML files
│   ├── login.yaml
│   ├── create_schema.yaml
│   ├── upload_data.yaml
│   ├── convert_data.yaml
│   └── verify_output.yaml
└── workflows/          # Composed workflows that chain atomic tasks
    ├── smoke_test.yaml
    └── full_data_pipeline.yaml
```

## Tasks (Phase 2)

| Task | Inputs | Outputs |
|------|--------|---------|
| `login` | username, password | session confirmation, dashboard URL |
| `create_schema` | schema name, field definitions | schema ID |
| `upload_data` | file path, dataset name | dataset ID, row count |
| `convert_data` | dataset ID, schema ID, conversion type | job ID, status |
| `verify_output` | job ID, expected fields | pass/fail, diff report |

## Workflows (Phase 3)

| Workflow | Chains | Purpose |
|----------|--------|---------|
| `smoke_test` | login → verify_output | Validate app is up and auth works |
| `full_data_pipeline` | login → create_schema → upload_data → convert_data → verify_output | End-to-end data processing |

## Notes

- All tasks use environment variables for credentials — never hardcode
- Task YAML files are versioned alongside the code
- See `specs/` for detailed specifications of each task
