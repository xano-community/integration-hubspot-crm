function "hubspot_create_contact" {
  description = "Create a new contact in HubSpot"
  input {
    email email { description = "Contact email address" }
    text firstname? { description = "Contact first name" }
    text lastname? { description = "Contact last name" }
    text phone? { description = "Contact phone number" }
    text company? { description = "Company name" }
    text website? { description = "Contact website URL" }
    json custom_properties? { description = "Additional HubSpot properties as key-value pairs" }
  }
  stack {
    var $properties {
      value = {
        email: $input.email
      }
    }
    var.update $properties { value = $properties|set_ifnotempty:"firstname":$input.firstname }
    var.update $properties { value = $properties|set_ifnotempty:"lastname":$input.lastname }
    var.update $properties { value = $properties|set_ifnotempty:"phone":$input.phone }
    var.update $properties { value = $properties|set_ifnotempty:"company":$input.company }
    var.update $properties { value = $properties|set_ifnotempty:"website":$input.website }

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
      url = "https://api.hubapi.com/crm/v3/objects/contacts"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.HUBSPOT_ACCESS_TOKEN, "Content-Type: application/json"]
      params = { properties: $properties }
      mock = {
        "creates contact successfully": { response: { status: 201, result: { id: "501", properties: { email: "jane@acme.com", firstname: "Jane", lastname: "Smith", createdate: "2024-01-15T10:30:00.000Z" } } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 201) {
      error_type = "standard"
      error = "HubSpot API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates contact successfully" {
    input = { email: "jane@acme.com", firstname: "Jane", lastname: "Smith" }
    expect.to_not_be_null ($response.id)
    expect.to_equal ($response.properties.email) { value = "jane@acme.com" }
  }
}