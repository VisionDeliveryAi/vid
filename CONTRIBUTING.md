# Contributing to ViD

ViD / VisionDelivery.ai is maintained, operated and published by [AI Value Link](https://aivaluelink.com). The official project website is [VisionDelivery.ai](https://visiondelivery.ai), and contributions are coordinated through [VisionDeliveryAi/vid](https://github.com/VisionDeliveryAi/vid).

We welcome contributions of code, prompts, workflows, tests and documentation.

## Contribution licence

By intentionally submitting a contribution for inclusion in ViD, you agree to license that contribution under the Apache License, Version 2.0, to the extent you own or are authorised to license the relevant rights. The grant includes the applicable copyright and patent permissions in that licence and is available to the project Founder, AI Value Link and subsequent recipients.

All inbound contributions accepted for inclusion in ViD are licensed under Apache 2.0, regardless of the outbound licence of the core materials or any particular release. See [LICENSE](LICENSE) for the complete terms.

You retain any copyright you hold in your contribution. Contributing does not assign copyright to the Founder or AI Value Link. No separate contributor licence agreement is required by this contribution process; the express Apache contribution terms and the authority confirmation below apply.

## Authority and provenance

Submit only material that you have the right to contribute under these terms. Obtain employer, client or other rights-holder permission where necessary. Identify incorporated third-party material, its source, its licence and any notices that must be retained. Do not present someone else's work as your own or remove required notices.

Do not submit credentials, private customer material, personal data or other confidential information. Customer-specific deliverables must remain separate from reusable project contributions unless the necessary permissions have been obtained.

## Developer Certificate of Origin (DCO)

All contributions to ViD are made under the repository's [Apache License 2.0](LICENSE). By signing off a commit, you certify that the contribution complies with the [Developer Certificate of Origin 1.1](DCO): in short, that you have the right to submit it.

Every commit you contribute must contain a `Signed-off-by` line. The standard way to add it is:

```sh
git commit -s -m "commit message"
```

This produces a line with the name and email address from your Git settings, which must match the commit's author:

```text
Signed-off-by: Full Name <email@example.com>
```

Use an email address you are authorised to make public: the contribution and its sign-off are a public record that may be retained and redistributed. If a commit in your pull request lacks the line, add it with `git commit --amend -s` for the last commit, or `git rebase --signoff main` for all of the branch's commits, then update the pull request.

The sign-off only records where a contribution comes from and your right to submit it. It is not a copyright assignment and does not transfer ownership of your work to ViD or its maintainers.

If the project or contribution is private and the DCO's public-contribution certification is not accurate, contact the maintainers for a written Apache 2.0 contribution and provenance confirmation instead. Do not make an inaccurate DCO certification.

## AI-assisted work

AI-assisted contributions are welcome under the same contribution terms. Review the submitted material, understand its behaviour and take responsibility for its suitability. Identify known third-party sources, copied material and applicable restrictions. Do not submit AI output that you know you are not authorised to contribute.

Describe material AI assistance in your pull request, including the tool used and the human review or verification performed. You do not need to publish private prompts or conversation logs. AI assistance does not itself establish copyright ownership or clear third-party rights.

## Propose and verify a change

1. Check existing issues and pull requests for related work. Discuss substantial changes with the maintainers before investing in a large implementation.
2. Follow the repository's development instructions and applicable project conventions. Keep changes focused and include relevant documentation.
3. Run the checks appropriate to the change using the repository's documented process. Add or update meaningful tests when behaviour changes.
4. In the pull request, explain the problem, the resulting behaviour and the verification performed. Identify third-party material and material AI assistance.
5. Include the required public DCO sign-offs or the agreed private contribution confirmation.

Maintainers review contributions for project fit, quality, licensing and provenance. Submission does not guarantee acceptance. Contribution alone does not appoint you as an official maintainer, operator or branded commercial provider.

## How a contribution reaches a release

The public `main` holds finished releases only, one commit for each. Pull requests are therefore not merged on GitHub.

1. Start your branch from the latest `main`. For anything larger than a fix, open an issue first and wait for a maintainer's yes.
2. Add a self-test case for each change in behaviour, in `checks/selftest/cases/`, and its name to `checks/selftest/shipped`. Leave the version number alone.
3. Run your cases and those close to your change, and give the results in the pull request. You do not need to run the full suite:

   ```sh
   sh checks/selftest/run.sh --since origin/main <case> <case>
   ```

4. A maintainer reviews the pull request and accepts it, sends it back with what must change, or declines it with the reason.
5. Accepted commits are copied into the next release with your name and sign-off. The founder runs the full suite, merges and publishes.
6. The release's commit names you as co-author and carries your sign-off. Your pull request is then closed with the number of the release.

If a newer release has changed the same lines, you are asked to rebase your branch on `main`.

Report vulnerabilities using [SECURITY.md](SECURITY.md), rather than a public issue.
