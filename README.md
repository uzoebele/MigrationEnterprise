# MigrationEnterprise

A lab for migrating a legacy WordPress and MySQL site to AWS.

- `terraform/bootstrap` manages the shared Terraform state bucket.
- `terraform/testing`, `terraform/staging`, and `terraform/prod` define separate environments.
- `ansible/` contains server setup playbooks and EC2 inventories.

Review infrastructure changes with `terraform plan` from the relevant environment folder before applying them.

## Progress

**Last updated:** 2026-12-21
**Deadline:** 2026-12-24 (72 hours)
**Status:** Fresh start. The previous build was fully torn down (AWS resources, code and the old GitHub repo were deleted).
**Next step:** Phase 1: create the new GitHub repo and `.gitignore`.

### Phases

- [ ] **1. Foundation:** new GitHub repo, `.gitignore`, bootstrap state bucket + KMS key
- [ ] **2. Testing infrastructure:** network, NAT, server + SSM, database, load balancer
- [ ] **3. Testing configuration:** Ansible installs WordPress + nginx over SSM
- [ ] **4. Data migration:** move the legacy site's database and uploaded files into testing
- [ ] **5. Staging and prod:** copy what works in testing (prod adds autoscaling)
- [ ] **6. CI/CD:** GitHub Actions with OIDC (no stored AWS keys), approval gates on staging and prod
- [ ] **7. Cutover:** switch the live site to AWS, clean up

### Decisions

- **Region:** `eu-west-2` (London).
- **One AWS account for all three environments.** Each environment is kept apart by its name prefix, network range, state file and encryption key.
- **Manual first, then automate.** Every step is run by hand first, then the same commands go into GitHub Actions.
- **No SSH.** Servers are reached through AWS Systems Manager (SSM).
- **The live database cutover is always started by a person,** never automatically on a push.
- **Run Terraform only from Windows PowerShell** so the provider files stay consistent.
- **This AWS account also holds other projects.** Only touch resources named `MigrationEnt` / `migrationent`.

### Session log

| Date | What we did | Problems / notes |
|---|---|---|
| 2026-12-21 | Tore down the old build and decided to restart from scratch. | Old build was half-applied and mixed Linux and Windows Terraform runs, which caused provider errors. |

### End-of-session checklist

1. Update **Last updated**, **Status** and **Next step** above.
2. Tick off finished phases and add a row to the session log.
3. Commit and push.
