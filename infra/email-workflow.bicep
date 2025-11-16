// Azure Logic Apps - Email Notification Workflow
// This template creates a Logic App for sending email notifications

@description('The name of the Logic App')
param logicAppName string = 'logicapp-email-${uniqueString(resourceGroup().id)}'

@description('Location for all resources')
param location string = resourceGroup().location

@description('Tags to apply to all resources')
param tags object = {
  Environment: 'Development'
  Project: 'Logic-Apps-Demo'
  CreatedBy: 'Bicep-Template'
  Type: 'Email-Workflow'
}

// Logic App for Email Notifications
resource emailLogicApp 'Microsoft.Logic/workflows@2019-05-01' = {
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
                to: {
                  type: 'string'
                  description: 'Email recipient'
                }
                subject: {
                  type: 'string'
                  description: 'Email subject'
                }
                message: {
                  type: 'string'
                  description: 'Email message body'
                }
                priority: {
                  type: 'string'
                  enum: ['Low', 'Normal', 'High']
                  description: 'Email priority level'
                }
                attachments: {
                  type: 'array'
                  description: 'Optional attachments'
                }
              }
              required: ['to', 'subject', 'message']
            }
          }
        }
      }
      actions: {
        Compose_Email_Data: {
          type: 'Compose'
          inputs: {
            emailId: '@guid()'
            timestamp: '@utcnow()'
            recipient: '@triggerBody().to'
            subject: '@triggerBody().subject'
            message: '@triggerBody().message'
            priority: '@coalesce(triggerBody().priority, \'Normal\')'
            status: 'Processed'
            workflowName: '@workflow().name'
            runId: '@workflow().run.name'
            emailValid: '@contains(triggerBody().to, \'@\')'
            validation: '@if(contains(triggerBody().to, \'@\'), \'Valid email format\', \'Invalid email format\')'
          }
          runAfter: {}
        }
        Email_Response: {
          type: 'Response'
          kind: 'Http'
          inputs: {
            statusCode: 200
            headers: {
              'Content-Type': 'application/json'
              'X-Email-Service': 'Logic Apps Email Workflow'
              'X-Request-Id': '@workflow().run.name'
            }
            body: {
              success: true
              message: 'Email notification workflow executed'
              emailId: '@outputs(\'Compose_Email_Data\').emailId'
              timestamp: '@outputs(\'Compose_Email_Data\').timestamp'
              recipient: '@outputs(\'Compose_Email_Data\').recipient'
              subject: '@outputs(\'Compose_Email_Data\').subject'
              priority: '@outputs(\'Compose_Email_Data\').priority'
              validation: '@outputs(\'Compose_Email_Data\').validation'
              note: 'This is a demo workflow. No actual email was sent.'
            }
          }
          runAfter: {
            Compose_Email_Data: [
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
@description('The name of the Email Logic App')
output logicAppName string = emailLogicApp.name

@description('The resource ID of the Email Logic App')
output logicAppId string = emailLogicApp.id

@description('The callback URL for the email HTTP trigger')
output triggerUrl string = listCallbackUrl(resourceId('Microsoft.Logic/workflows/triggers', emailLogicApp.name, 'manual'), '2019-05-01').value

@description('Email Logic App access endpoint')
output logicAppUrl string = 'https://portal.azure.com/#@microsoft.onmicrosoft.com/resource${emailLogicApp.id}'
