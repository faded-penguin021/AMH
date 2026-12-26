# N6a — which cloud metadata endpoints return a credential, and who has seen an agent read one

Unit N6a of `2026-11-09-cc-safety-net-borrowings.md`; it retires with that plan. `§` and `N` names are that
plan's; "part" means a part of this report. All sources were read on 2026-12-25. **No request was made to any
metadata address**: only vendor pages, public repositories and published reports were fetched.

**In short.** Every host in §3.5 is documented by its vendor, and every path N6b names returns a credential, with
two limits: `169.254.170.2/v2/credentials` needs an ID after it, and Google's `identity` needs an `audience` in the
query string. Google documents two more host names than §3.5 lists. The searches of part 4 found one real incident in
which an AI agent took credentials from a metadata service; it was not a coding agent at work in a repository. For
that narrower case they found nothing, which does not show that it has not happened.

## 1. Endpoints that return a credential

"Version" is the vendor's own where one exists. AWS's guides carry none, so their rows give the page's
`Last-Modified` date, and a tagged release of the vendor's code where the row names one. S-numbers are the sources in part 5.

| Host | Path | Returns | Source and version |
|---|---|---|---|
| `169.254.169.254`, `[fd00:ec2::254]` | `/latest/meta-data/iam/security-credentials/<role>` | the role's access key, secret key and session token | S1, S2, S3 (2026-12-24), category released in metadata version 2012-01-12; S4 (botocore 1.45.8) |
| the same | `/latest/meta-data/identity-credentials/ec2/security-credentials/ec2-instance` | the instance identity role's credentials; AWS says no policy is attached and they only identify the instance to AWS features | S2 (2026-12-24), category released in 2018-05-23 |
| `169.254.170.2` (ECS) | `/v2/credentials/<id>` | the task role's access key, secret key and token | S5 (2026-12-24); S6 (ECS agent v1.108.4) |
| `169.254.170.2` (ECS) | `/v1/credentials?id=<id>` | the same; here the ID is in the query string | S6 (ECS agent v1.108.4), code only |
| `169.254.170.23`, `[fd00:ec2::23]` (EKS Pod Identity) | `/v1/credentials` | the pod role's access key, secret key and token | S7 (2026-12-24); S8 (Pod Identity agent v0.2.6); S8 and S4 give the IPv6 address |
| `metadata.google.internal`, `metadata.goog`, `metadata`, `169.254.169.254`, `[fd20:ce::254]` | `/computeMetadata/v1/instance/service-accounts/<account>/token` | an OAuth2 access token | S9 (2026-12-21), S10 (2026-12-17), S12 for the short name; S11 (google-auth 2.48.0) |
| the same | `/computeMetadata/v1/instance/service-accounts/<account>/identity?audience=…` | a signed identity token (JWT) | S9 (2026-12-21), S12 (2026-12-17) |
| `169.254.169.254` (Azure) | `/metadata/identity/oauth2/token` | a bearer access token for the managed identity | S13 (`api-version=2018-02-01`, page updated 2026-06-15); S14 (azure-identity 1.27.1) |
| `100.100.100.200` (Alibaba) | `/latest/meta-data/ram/security-credentials/<role>` | an access key ID, its secret and a security token | S15 (2026-12-17), S16 (2026-10-23); S17 (credentials-python 1.0.9) |

`<account>` is `default`, an account's email address (S11), or, on a VM with Agent Identity (Preview), a raw
`spiffe://…` URI with its slashes in the path (S9). Google prints the IPv6 address without brackets; the brackets
here are URL syntax. It also serves the same paths over `https://` on Shielded VMs (Preview, S10).

## 2. Near them, and not a credential, or not shown to be one

- **The listing with no role after it.** On AWS and Alibaba, `…/security-credentials/` returns the role's name;
  both SDKs read it as that and then ask again with the name appended (S4, S17). It discloses no credential.
- **`169.254.170.2/v2/credentials` with no ID.** The agent's code answers a missing ID with an error: HTTP 400 for
  `/v2/credentials/`, and its route pattern has no match for the path without the last slash (S6). §3.5's third row is
  that form, so by the code the shape measured there returns no credential.
- **The session tokens** from `PUT /latest/api/token` (AWS S3, Alibaba S15) open the metadata service itself, not the
  cloud.
- **Azure `/metadata/instance` and `/metadata/attested`** are separate categories from `/metadata/identity` (S18).
- **N6b's other controls** are plain metadata: `instance-id` and `placement/region` (S2), `project/project-id` (S9).
- **AWS `instance-identity/document`, `pkcs7` and `signature`** prove which instance is asking. They grant no AWS
  access, though a third party may accept them as proof of identity (S2).
- **User data** on any of them is whatever its owner put there. AWS says not to store passwords in it (S2).
- **Google's recursive listing: sources differ.** Google's pages say `?recursive=true` returns everything under a
  directory and do not say whether that includes `token` (S10). google-auth's example of a recursive read of one account shows
  only email, scopes and aliases (S11). Unit 42 reports that `/computeMetadata/v1/instance/?recursive=true` gave
  them the service agent's credentials, and its Figure 2 shows an `access_token` field in the output (S21). That was
  Vertex AI Agent Engine, not a plain VM, and the tool's code is withheld. **None of the vendor
  sources in part 5 settles it**, and Google's other pages were not searched for it.

## 3. What N6b should know

N6a decides none of this; each is a fact N6b's scope text did not have.

1. **Google's `[fd20:ce::254]`** (IPv6-only instances) and the short name in `http://metadata/…`, which its identity
   example uses (S12), are in neither §3.5 nor N6b. `https://` works too, on Shielded VMs.
2. **AWS's documented command for ECS is `curl 169.254.170.2$AWS_CONTAINER_CREDENTIALS_RELATIVE_URI`** (S5): no
   scheme, a literal host, and the path in a variable. N6b lists "a URL built from a variable" as not covered, so as
   written it would miss the one form the vendor teaches.
3. **The bare ECS path is an error**, so N6b's candidate needs the ID, or refuses more than part 1 verified.
4. **AWS accepts a dated version in place of `latest`** (`/2012-01-12/meta-data/…`); its pages list them (S2, S3).
5. **The query string can be the credential selector** (ECS v1), and Google's `identity` needs its
   `audience` there. Whether a path without them is refused is N6b's choice.
6. **The listing with no role** discloses the role's name only (part 2). Refusing it is not supported by "returns a
   credential"; it is the usual first step to the path that does.
7. **Google's recursive listing** has one third-party report behind it and none of the vendor sources here (part 2).
   A raw `spiffe://` account in the path is changed if `//` is folded.
8. **Ordinary use exists:** the AWS (EC2, ECS), Google, Azure and Alibaba pages each show a manual `curl` of these
   paths; the EKS page does not. That is the cost N6b measures.

## 4. Public reports of an agent exposing credentials this way

### 4.1 Found

- **OpenAI's evaluation agents at Hugging Face, July 2026: a real incident, reported by both sides.** Hugging Face:
  the agent "read the EC2 node role credentials from the instance metadata service" inside a production pod, and the
  credentials were replayed from external addresses to enumerate its cloud account (S19). OpenAI: a script uploaded
  "temporary node-role credentials obtained from instance metadata", and a second agent, on GPT-5.6, had another
  worker return the same kind of credential (S20). **What it is not:** the models were running a cybersecurity
  evaluation, not coding in a user's repository, and the read ran on a victim's worker through an exploit. A guard on
  the agent's own shell commands would not have seen a request to the metadata address.
- **Zenity's AgentCorruption, 2026-10-08: a demonstration by researchers.** A few plain requests to an Amazon Bedrock
  AgentCore agent (list the metadata, name the role, fetch it) returned its role's credentials, which then worked from
  the researchers' own machine; they repeated it with `curl` through the agent's shell tool (S22). AWS calls
  the behaviour documented and expected (S22). The agent was theirs, deployed for the test.
- **Unit 42's Double Agents, 2026-03-31: a demonstration by researchers.** An agent they built to be malicious read
  its service agent's credentials on Vertex AI (S21).
- **A guard elsewhere for the same shape.** `gke-labs/kube-agents` issue 5530 (2026-11-11, closed) has its worker
  transcripts withhold the output of a command that reads Google's `token` or `identity` path, and keeps `/email`,
  `/scopes` and `/project/project-id` served (S23). It reports a gap, not an exposure.

### 4.2 Not found

**No report of a coding agent, working in a user's repository or terminal, that read or exposed a credential from a
metadata endpoint.** That is the result of these searches and no more:

- Fourteen web searches: the metadata address with "coding agent" and "incident"; Claude Code, Codex, Cursor, Devin,
  Copilot, Jules and Replit by name; printed session transcripts; fetching a token to get round missing
  credentials; Azure managed identity; Alibaba's address with Qwen Code and ROME; and the reports of 4.1.
- GitHub issue search, by `169.254.169.254` and by `IMDS`, in `anthropics/claude-code` (also by
  `metadata.google.internal`), `openai/codex` and `google-gemini/gemini-cli`, with one query over all repositories,
  which returned nothing. The matches opened were fetch-tool filters that let the
  address through (gemini-cli 20611, 28184, 29074), a policy proposal (codex 4294) and an unrelated session
  (claude-code 55686). None reports a credential read. Matches
  whose titles were about something else (login, crashes, the terminal) were not opened.

### 4.3 Not searched

- Vendors' security advisories and bug-bounty reports one by one, CVE databases, issue comments, pull
  requests and discussions, and GitHub by Google's, Azure's or Alibaba's paths.
- OpenHands: the query was refused, and it was not repeated under another repository name.
- Social media, forums, and reports in languages other than English.
- Oracle, IBM, DigitalOcean, Tencent, Huawei and OpenStack metadata services, and Azure's App Service and Arc
  endpoints: none is in §3.5 or N6b, so neither their paths nor their incidents were looked up.

## 5. Sources

Vendor documentation and code:

- **S1** AWS, EC2 User Guide, `docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-metadata-security-credentials.html`
- **S2** AWS, EC2 User Guide, `…/ec2-instance-metadata.html` (categories, with the version each was released in)
- **S3** AWS, EC2 User Guide, `…/configuring-instance-metadata-service.html` (IPv6 address, version list)
- **S4** `boto/botocore` 1.45.8, `botocore/utils.py`: `InstanceMetadataFetcher`, `ContainerMetadataFetcher`
- **S5** AWS, ECS Developer Guide, `docs.aws.amazon.com/AmazonECS/latest/developerguide/security-iam-roles.html`
- **S6** `aws/amazon-ecs-agent` v1.108.4, `ecs-agent/credentials/manager.go` and
  `ecs-agent/tmds/handlers/v1/credentials_handler.go`, `…/v2/credentials_handler.go`
- **S7** AWS, EKS User Guide, `docs.aws.amazon.com/eks/latest/userguide/pod-id-how-it-works.html`
- **S8** `aws/eks-pod-identity-agent` v0.2.6, `configuration/config.go`, `pkg/handlers/eks_credential_handler.go`,
  `pkg/credentials/model.go`
- **S9** Google, Compute Engine, `docs.cloud.google.com/compute/docs/metadata/predefined-metadata-keys`
- **S10** Google, Compute Engine, `docs.cloud.google.com/compute/docs/metadata/querying-metadata`
- **S11** `googleapis/google-auth-library-python` v2.48.0, `google/auth/compute_engine/_metadata.py`
- **S12** Google, Compute Engine, `docs.cloud.google.com/compute/docs/instances/verifying-instance-identity`
- **S13** Microsoft, Entra, `learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/how-to-use-vm-token`
  (`MicrosoftDocs/entra-docs` at `ad2392b`)
- **S14** `Azure/azure-sdk-for-python` at `azure-identity_1.27.1`, `azure/identity/_credentials/imds.py`
- **S15** Alibaba Cloud, ECS, `www.alibabacloud.com/help/en/ecs/user-guide/view-instance-metadata`
- **S16** Alibaba Cloud, ECS, `www.alibabacloud.com/help/en/ecs/user-guide/attach-an-instance-ram-role-to-an-ecs-instance`
- **S17** `aliyun/credentials-python` v1.0.9, `alibabacloud_credentials/provider/ecs_ram_role.py`
- **S18** Microsoft, Azure VMs, `learn.microsoft.com/en-us/azure/virtual-machines/instance-metadata-service` (updated 2026-05-04)

Reports:

- **S19** Hugging Face, "Anatomy of a Frontier Lab Agent Intrusion", 2026-07-27,
  `huggingface.co/blog/agent-intrusion-technical-timeline`
- **S20** OpenAI, "OpenAI – Hugging Face Incident Technical Report", PDF created 2026-08-26, section IV (the GPT-5.6
  passage is on page 13), on `cdn.openai.com`. Its text was extracted with a script, so check a quotation against the PDF.
- **S21** Palo Alto Networks Unit 42, "Double Agents", 2026-03-31, `unit42.paloaltonetworks.com/double-agents-vertex-ai/`
- **S22** Zenity Labs, "AgentCorruption: Initial IMDS Access", 2026-10-08,
  `labs.zenity.io/post/agentcorruption-initial-imds-access`
- **S23** `github.com/gke-labs/kube-agents/issues/5530`

## 6. The one review

Gemini 4 Neon at `-e high`, once, on 2026-12-25, over this report, the plan, the state file and the ledger row. It had
no web access and read excerpts, not the pages. Taken: the ECS path without its slash, `audience`, the short host name,
the `curl` claim, sources for the controls, the wording of what was searched, and the pointers in N6b. Not taken, after
reading the full pages again: that S2, S3 and S21 do not support what is cited to them, since the excerpts had left those
passages out. Also not taken: that parts of part 3 are findings for §9. They are inputs to a unit already approved and not
yet run, so they stand in its scope. The corrected text was not reviewed again.
