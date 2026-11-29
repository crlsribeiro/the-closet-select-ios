# 10. AWS region us-east-2 (account home region)

- Status: Accepted
- Date: 2026-11-29
- Supersedes: [ADR 0007](0007-single-region-us-east-1.md)

## Context
ADR 0007 chose a single region, us-east-1. The AWS account was created through AWS "projects" (new console experience), where each project has a **home region**. This project's home region is **us-east-2 (Ohio)**, and regional services outside the home region are denied by a service control policy that the account cannot override. The first sandbox deploy failed in us-east-1 for this reason and succeeded in us-east-2.

## Decision
Run the whole backend in **us-east-2 (Ohio)**. Everything else in ADR 0007 still applies: a single region serving Brazil, the United States and Europe.

## Rationale
- us-east-2 is the only region the account allows.
- For this app it is practically equivalent to us-east-1: same US East latency profile, same pricing for the services we use, and Cognito, AppSync, DynamoDB, S3, Lambda and EventBridge are all available.
- Creating another project with a different home region adds setup with no real benefit.

## Consequences
- Bedrock model choice may be slightly smaller than in us-east-1; cross-region inference stays an option if a needed model is missing.
- The privacy policy states that data is stored in the United States (unchanged).
- Cognito user pools cannot move regions, so this decision is final for production users.
