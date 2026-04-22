# HubSpot Integration for Xano

Create and manage contacts and deals in HubSpot CRM directly from your Xano workflows.

## Functions

| Function | Description |
| --- | --- |
| `hubspot_create_contact` | Creates a new contact in HubSpot CRM. |
| `hubspot_create_deal` | Creates a new deal in HubSpot CRM. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-hubspot-crm into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-hubspot-crm.git
   cd integration-hubspot-crm
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. Log in to your HubSpot account and navigate to Settings > Integrations > Private Apps.
2. Create a new private app with scopes for crm.objects.contacts.write and crm.objects.deals.write.
3. Copy the generated access token.
4. In your Xano workspace, set the environment variable HUBSPOT_ACCESS_TOKEN to your private app access token.

Environment variables used by this integration:

- `HUBSPOT_ACCESS_TOKEN`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "hubspot_create_contact" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `hubspot_create_contact`

Creates a contact record in HubSpot with properties such as email, first name, last name, and phone number. Returns the new contact's ID and properties on success. Use this to automatically sync user signups or form submissions from your app into your HubSpot CRM.

### `hubspot_create_deal`

Creates a deal record in HubSpot with properties like deal name, stage, amount, and close date. Returns the new deal's ID and properties on success. Ideal for automatically creating sales opportunities in your pipeline when users take specific actions in your application.

## License

MIT — see [LICENSE](./LICENSE).
