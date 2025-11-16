// Azure Logic Apps Infrastructure (Consumption-based)
// This template creates a Logic App Consumption with required dependencies

@description('The name of the Logic App')
param logicAppName string = 'logicapp-consumption-${uniqueString(resourceGroup().id)}'

@description('Location for all resources')
param location string = resourceGroup().location

@description('Tags to apply to all resources')
param tags object = {
  Environment: 'Development'
  Project: 'Logic-Apps-Demo'
  CreatedBy: 'Bicep-Template'
  Type: 'Consumption'
}

// Logic App Consumption resource
resource logicApp 'Microsoft.Logic/workflows@2019-05-01' = {
  name: logicAppName
  location: location
  tags: tags
  properties: {
    state: 'Enabled'
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      contentVersion: '1.0.0.0'
      parameters: {}
      triggers: {
        manual: {
          type: 'Request'
          kind: 'Http'
          inputs: {
            method: 'POST'
            schema: {
              type: 'object'
              properties: {
                name: {
                  type: 'string'
                  description: 'Name of the caller'
                }
                message: {
                  type: 'string'
                  description: 'Message from the caller'
                }
                data: {
                  type: 'object'
                  description: 'Any data to process'
                }
              }
            }
          }
        }
      }
      actions: {
        'Compose_Response_Body': {
          type: 'Compose'
          inputs: {
            timestamp: '@utcnow()'
            requestId: '@workflow().run.name'
            message: 'Hello from Logic Apps Consumption!'
            inputData: '@triggerBody()'
            processedAt: '@utcnow()'
            status: 'success'
            workflowName: '@workflow().name'
            triggerType: 'HTTP Request'
          }
          runAfter: {}
        }
        Response: {
          type: 'Response'
          kind: 'Http'
          inputs: {
            statusCode: 200
            headers: {
              'Content-Type': 'application/json'
              'X-Processed-By': 'Azure Logic Apps Consumption'
              'X-Request-Id': '@workflow().run.name'
            }
            body: '@outputs(\'Compose_Response_Body\')'
          }
          runAfter: {
            'Compose_Response_Body': [
              'Succeeded'
            ]
          }
        }
      }
      outputs: {}
    }
    parameters: {}
  }
}

// Outputs
@description('The name of the Logic App')
output logicAppName string = logicApp.name

@description('The resource ID of the Logic App')
output logicAppId string = logicApp.id

@description('The callback URL for the HTTP trigger')
output triggerUrl string = listCallbackUrl(resourceId('Microsoft.Logic/workflows/triggers', logicApp.name, 'manual'), '2019-05-01').value

@description('Logic App access endpoint')
output logicAppUrl string = 'https://portal.azure.com/#@microsoft.onmicrosoft.com/resource${logicApp.id}'