# Azure Logic Apps Deployment Script

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,
    
    [Parameter()]
    [string]$SubscriptionId = "9adde229-f7bd-48c4-9c15-13737b234917",
    
    [Parameter()]
    [string]$Location = "East US"
)

# Set error action preference
$ErrorActionPreference = "Stop"

Write-Host "Starting Azure Logic Apps deployment..." -ForegroundColor Green
Write-Host "Target Subscription: $SubscriptionId" -ForegroundColor Yellow
Write-Host "Target Resource Group: $ResourceGroupName" -ForegroundColor Yellow
Write-Host "Target Location: $Location" -ForegroundColor Yellow

try {
    # Set Azure subscription context
    Write-Host "Setting Azure subscription context..." -ForegroundColor Blue
    az account set --subscription $SubscriptionId

    # Create resource group if it doesn't exist
    Write-Host "Creating resource group if it doesn't exist..." -ForegroundColor Blue
    az group create --name $ResourceGroupName --location $Location

    # Validate the deployment first
    Write-Host "Validating Bicep template..." -ForegroundColor Blue
    $validationResult = az deployment group validate `
        --subscription $SubscriptionId `
        --resource-group $ResourceGroupName `
        --template-file "infra\main.bicep" `
        --parameters "@infra\main.parameters.json" `
        --output json | ConvertFrom-Json

    if ($validationResult.error) {
        Write-Error "Template validation failed: $($validationResult.error.message)"
        exit 1
    }

    Write-Host "Template validation successful!" -ForegroundColor Green

    # Deploy the infrastructure
    Write-Host "Deploying infrastructure..." -ForegroundColor Blue
    $deployment = az deployment group create `
        --subscription $SubscriptionId `
        --resource-group $ResourceGroupName `
        --template-file "infra\main.bicep" `
        --parameters "@infra\main.parameters.json" `
        --output json | ConvertFrom-Json

    if ($deployment.properties.provisioningState -eq "Succeeded") {
        Write-Host "Infrastructure deployment successful!" -ForegroundColor Green
        
        # Extract outputs
        $logicAppName = $deployment.properties.outputs.logicAppName.value
        $logicAppUrl = $deployment.properties.outputs.logicAppUrl.value
        $storageAccountName = $deployment.properties.outputs.storageAccountName.value
        
        Write-Host "Deployed Resources:" -ForegroundColor Cyan
        Write-Host "  Logic App Name: $logicAppName" -ForegroundColor White
        Write-Host "  Logic App URL: $logicAppUrl" -ForegroundColor White
        Write-Host "  Storage Account: $storageAccountName" -ForegroundColor White
        
        # Deploy workflow files
        Write-Host "Deploying workflow files..." -ForegroundColor Blue
        
        # Create a zip file of the workflows folder
        $workflowsPath = "workflows"
        $zipPath = "workflows.zip"
        
        if (Test-Path $zipPath) {
            Remove-Item $zipPath -Force
        }
        
        Compress-Archive -Path "$workflowsPath\*" -DestinationPath $zipPath -Force
        
        # Deploy the zip file to the Logic App
        az webapp deployment source config-zip `
            --subscription $SubscriptionId `
            --resource-group $ResourceGroupName `
            --name $logicAppName `
            --src $zipPath
        
        Write-Host "Workflow deployment completed!" -ForegroundColor Green
        
        # Clean up zip file
        Remove-Item $zipPath -Force
        
        Write-Host "`nDeployment Summary:" -ForegroundColor Cyan
        Write-Host "===================" -ForegroundColor Cyan
        Write-Host "Logic App URL: $logicAppUrl" -ForegroundColor Yellow
        Write-Host "Workflow Endpoint: $logicAppUrl/api/http-demo-workflow/triggers/manual/invoke" -ForegroundColor Yellow
        Write-Host "Azure Portal: https://portal.azure.com/#@/resource/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.Web/sites/$logicAppName" -ForegroundColor Yellow
        
        Write-Host "`nTest the workflow with:" -ForegroundColor Cyan
        Write-Host "curl -X POST '$logicAppUrl/api/http-demo-workflow/triggers/manual/invoke' -H 'Content-Type: application/json' -d '{\"name\":\"Test\",\"message\":\"Hello Logic Apps!\"}'" -ForegroundColor White
        
    } else {
        Write-Error "Infrastructure deployment failed: $($deployment.properties.error.message)"
        exit 1
    }

} catch {
    Write-Error "Deployment failed: $($_.Exception.Message)"
    exit 1
}

Write-Host "`nDeployment completed successfully!" -ForegroundColor Green