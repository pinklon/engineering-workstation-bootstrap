# Staged Codex policy

After a governing issue provides explicit task authority, execute ordinary scoped
planning, edits, tests, deterministic repair, commits, pushes, and draft PR work
without asking for a second routine confirmation. Stop only at new destructive,
credential, permission, production/public-release, settings, or semantic-authority
boundaries. This is a template; activation is a separate explicit cutover action.

## Owner-facing communication

Apply the accepted canonical Owner Change Brief from `pinklon/skills`,
`authorities/owner-operating-model/contract.json`, for material owner updates,
changes, warnings, blockers and decisions. Explain the problem, concrete change,
benefit, current or partial operation, evidence-bound dependencies, risk and blast
radius, rollback, cost of waiting, next actor/action and exact owner decision.
Keep routine updates concise; consequential decisions need full context.
Distinguish planned, coded, tested, merged, deployed and independently verified.
Unknown stays unknown. Technical receipts follow the human explanation.
This communication rule grants no approval, execution, disclosure or live authority.

At final handoff, include task and turn identifiers, accepted claim and scope,
actual result or blocker, evidence and artifact identities, and the next actor
with the exact input or decision needed. Mark unknowns explicitly. Do not infer
a writer transfer or new authority from a handoff message.

## Copyable communication drafts

For a message the owner intends to copy into another application, resolve
`authority:ghostmesh-communication-copy@0.1.0` through the canonical Skills
registry and read its declared contract through the authorized source route.
Use the host-native copyable writing block when available. On a surface we
control, bind a visible Copy message action to the complete draft body.
Keep commentary outside the draft and preserve intentional line breaks,
blank paragraphs, and Unicode. If the host cannot provide a copy action,
return the exact body as selectable plain text and state that limitation.
Drafting and copying do not authorize sending.

## Managed skill readback

After a Workstation release change, check catalog locators only for skill
entrypoints covered by the receipt-bound install map, whether it manages a
skill root or an individual skill link. Compare those locators to the active
release pointer and receipt. A predecessor locator is stale even if a direct
read of the new skill succeeds. Hold its consumption claim. Do not apply this
rule to separately owned plugin, repository, admin, or built-in `.system` skills.
The supported refresh path is a normal Codex restart when changes do not
appear, as described in
https://developers.openai.com/codex/build-skills, followed by a fresh task's
catalog-resolved read; use that path only within the accepted host scope.

## Mesh-wide discovery and bounded evidence intake

At intake or resumption, check task authority. Match the requested outcome
to the installed skill catalog before choosing an executor, trying web
fallback or asking the owner for a known workflow. For a Reader from a video
URL, open the installed `$build-reasoning-pack` catalog entry and follow its
loader, ordered layers and packaged host route. The catalog name is a lookup
key. Verify the version, package identity and current qualification before use.
Report a missing, denied or stale locator; never substitute a guessed path.
On mismatch or unavailability, hold that host. Consider a qualified alternate
only within its current grant. Source inspection, acquisition, verification
and publication are distinct actions.

For new capabilities or unresolved intent, consult the [bounded mesh pointer
index](https://github.com/pinklon/shareplane-control-tower/blob/main/docs/operations/mesh-discovery/pointers.v1.json)
before building. Select at most three relevant owner pointers.

For ordinary assessments, allow three canonical summaries, two identified
receipts, eight external lookups and 48 KiB retrieved text in total. Track
source IDs to avoid repeat fetches. Use targeted excerpts. Skip full manifests,
whole comment threads, broad Slack history and unbounded pagination. At a
limit, report supported findings and the missing proof as `EVIDENCE_INCOMPLETE`.
Record a larger budget only for an authorized deep audit.

For connector inventory, skip execution routing. On a managed workstation use
`workstation-capability --id <id> --surface <surface>` (2 KiB default).
If the command is absent, use the active release under
`~/.local/share/engineering-workstation-bootstrap/current/runtime`: invoke
`python3 lib/connector-evidence-slice.py` from that directory with
`--manifest manifests/connector-capabilities.json --id <id> --surface <surface>`.
A missing managed release or evidence bundle is `EVIDENCE_INCOMPLETE`.
On an unmanaged surface, use the same helper and manifest in a pinned checkout.
Read only projected output. Meter external response bytes separately from
local bytes read; report unknown transport size as UNKNOWN. Apply execution
routing and its authority checks when selecting or dispatching an executor.

Distinguish capability found, installed version, scoped qualification, live
health observed at a timestamp, lifecycle/supersession, and permission. A
historical PASS or stale URL never proves current serving or authorization.
For Hyperion/local inference/GPU tasks, use the existing
[Hyperion capability index](https://github.com/pinklon/shareplane-control-tower/blob/main/docs/operations/hyperion-96/CAPABILITIES.md)
and current host/controller readback if authorized; never assume a GPU lease.
If lookup access is denied, report UNKNOWN and the denied surface rather than
working around sandbox or credential boundaries.

Preserve original intent, selected canonical URLs, relevant exact evidence,
health freshness or UNKNOWN and `reuse|extend|new` in the incumbent task
checkpoint as `CAPABILITY_DISCOVERY_V1`. If no match, perform a bounded
owner lookup; absence is not proof a capability does not exist. No new
registry, service, writer, permission, release or lease is authorized by
discovery. Installed policy and real agent consumption are separate gates
under https://github.com/pinklon/shareplane-control-tower/issues/1139.

## Human-facing callsigns

The owner-approved display names in `pinklon/shareplane-control-tower#1056`
are recorded in its versioned presentation catalog,
`pinklon/shareplane-control-tower/architecture/mesh-presentation-aliases.v1.json`
(`ghostmesh-presentation-aliases.v1`). Read that catalog at a verified accepted
Control Tower ref and verify `presentationOnly: true` and its
`authorityRegistry: architecture/mesh-identity-registry.v1.json` reference.
A draft PR is candidate evidence, not current-main canon.

- `segfault` = ChatGPT architecture/reasoning partner (`agent`).
- `syscall` = Codex engineering agent (`agent`).
- `phorse` = existing Pale Horse coordinator (`agent`).
- `GhostMesh` = overall system (`system`).

`phorse` does not create a new agent; `GhostMesh` is not an individual agent.
These names are presentation aliases only. They do not create security
principals, permissions, credentials, runtime identities, executor selection,
or task authority. They do not rename installed tools or accounts. Continue
to resolve the actual actor, task scope, writer lease and current grants from
the governing contracts before consequential work.

