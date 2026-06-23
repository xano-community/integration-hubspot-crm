function "hubspot_create_deal" {
  description = "Create a new deal in HubSpot"
  input {
    text dealname { description = "Deal name/title" }
    text pipeline? { description = "Pipeline ID (defaults to default pipeline)" }
    text dealstage? { description = "Deal stage ID within the pipeline" }
    decimal amount? { description = "Deal amount/value" }
    text closedate? { description = "Expected close date (ISO 8601 format)" }
    json custom_properties? { description = "Additional HubSpot deal properties" }
  }
  stack {
    var $properties {
      value = {
        dealname: $input.dealname
      }
    }
    var.update $properties { value = $properties|set_ifnotempty:"pipeline":$input.pipeline }
    var.update $properties { value = $properties|set_ifnotempty:"dealstage":$input.dealstage }
    var.update $properties { value = $properties|set_ifnotempty:"amount":$input.amount }
    var.update $properties { value = $properties|set_ifnotempty:"closedate":$input.closedate }

    conditional {
      if ($input.custom_properties != null) {
        var $keys { value = $input.custom_properties|keys }
        foreach ($keys) {
          each as $key {
            var.update $properties { value = $properties|set:$key:($input.custom_properties|get:$key) }
          }
        }
      }
    }

    api.request {
      url = "https://api.hubapi.com/crm/v3/objects/deals"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.HUBSPOT_ACCESS_TOKEN, "Content-Type: application/json"]
      params = { properties: $properties }
      mock = {
        "creates deal successfully": { response: { status: 201, result: { id: "701", properties: { dealname: "Enterprise Plan", amount: "50000", dealstage: "appointmentscheduled", createdate: "2024-01-15T10:30:00.000Z" } } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 201) {
      error_type = "standard"
      error = "HubSpot API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates deal successfully" {
    input = { dealname: "Enterprise Plan", amount: 50000 }
    expect.to_not_be_null ($response.id)
    expect.to_equal ($response.properties.dealname) { value = "Enterprise Plan" }
  }
}