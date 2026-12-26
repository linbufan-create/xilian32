---
name: website-maintenance
description: Maintain Xianli-32 project documentation and official GitHub Pages website. Use for README updates, website design, navigation, architecture documentation, release notes, GitHub Pages deployment, accessibility, and project branding.
---

# Website Maintenance

## Mission

Maintain a professional public website for the Xianli-32 open-source FPGA CPU project.

## Website Goals

Communicate:

- Project vision and roadmap.
- CPU architecture.
- FPGA platform support.
- Build and simulation instructions.
- Verification status.
- Documentation and contribution guidelines.

## Technical Requirements

- Prefer GitHub Pages free hosting.
- Preserve the existing website framework and deployment workflow.
- Use relative URLs compatible with GitHub project pages.
- Support desktop and mobile layouts.
- Maintain accessible semantic HTML.
- Optimize images and page loading.

## Documentation Rules

Keep documentation consistent with the actual repository.

Never claim:

- An unsupported FPGA board works.
- Hardware testing was completed without evidence.
- A feature is implemented when it is only planned.
- Timing closure was achieved without timing reports.

Clearly distinguish:

- Implemented.
- Simulated.
- Synthesized.
- Hardware tested.
- Planned.

## Maintenance Workflow

1. Inspect the existing README and website.
2. Identify the framework and deployment configuration.
3. Review existing navigation and visual style.
4. Make scoped changes.
5. Check links, paths and responsive layout.
6. Run the website build.
7. Review the Git diff.
8. Prepare a pull request.

## Git Safety

- Never publish secrets or credentials.
- Never overwrite unrelated user changes.
- Preserve existing deployment configuration unless changes are required.
- Do not publish unverified technical claims.
- Do not push directly to main without authorization.
