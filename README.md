# Azure Logic Apps Project

A comprehensive Azure Logic Apps project demonstrating multiple workflow automation capabilities with a modern web interface.

## 🚀 Project Overview

This project showcases Azure Logic Apps integration with:
- **Multiple Logic App workflows** (General data processing & Email notifications)
- **Interactive web dashboard** for real-time testing
- **Infrastructure as Code** using Bicep templates
- **Complete deployment automation** with PowerShell scripts

## 📁 Project Structure

```
├── infra/                           # Infrastructure as Code (Bicep)
│   ├── main.bicep                   # Standard Logic App template
│   ├── main-consumption.bicep       # Consumption Logic App template
│   ├── email-workflow.bicep         # Email notification workflow
│   ├── main.parameters.json         # Standard deployment parameters
│   └── email-workflow.parameters.json # Email workflow parameters
├── workflows/                       # Logic App workflow definitions
│   ├── connections.json            # Workflow connections
│   ├── host.json                   # Host configuration
│   └── http-demo-workflow/         # Sample workflow
│       └── workflow.json           # Workflow definition
├── website/                         # Demo web interface
│   ├── index.html                  # Main HTML page
│   ├── styles.css                  # CSS styling
│   └── app.js                      # JavaScript functionality
├── deploy.ps1                      # Main deployment script
├── .gitignore                      # Git ignore file
└── README.md                       # This file
```

## 🎯 Deployed Workflows

### 1. General Data Processing Workflow
- **Name**: `logicapp-demo-consumption`
- **Purpose**: Processes daily data (weather, mood, activities)
- **Trigger**: HTTP POST request
- **Response**: Structured JSON with timestamp and processed data

### 2. Email Notification Workflow  
- **Name**: `logicapp-email-notification`
- **Purpose**: Email notification processing with validation
- **Features**: Email format validation, priority handling
- **Trigger**: HTTP POST request with email data

## ⚙️ Deployment Configuration

**Target Azure Subscription**: `9adde229-f7bd-48c4-9c15-13737b234917`  
**Resource Group**: `rg-logicapp-demo`  
**Region**: `East US`

## 🛠️ Prerequisites

- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
- Azure subscription access
- PowerShell (for deployment scripts)
- Git (for repository management)

## 🚀 Quick Start

### 1. Clone the Repository
```bash
git clone https://github.com/YOUR-USERNAME/azure-logic-apps-project.git
cd azure-logic-apps-project
```

### 2. Deploy Infrastructure
```powershell
# Deploy using Consumption plan (recommended)
az deployment group create `
  --subscription 9adde229-f7bd-48c4-9c15-13737b234917 `
  --resource-group rg-logicapp-demo `
  --template-file "infra\main-consumption.bicep" `
  --parameters "@infra\main.parameters.json"

# Deploy email workflow
az deployment group create `
  --subscription 9adde229-f7bd-48c4-9c15-13737b234917 `
  --resource-group rg-logicapp-demo `
  --template-file "infra\email-workflow.bicep" `
  --parameters "@infra\email-workflow.parameters.json"
```

### 3. Test the Workflows

#### Option A: Use the Web Interface
1. Open `website/index.html` in your browser
2. Switch between "General Workflow" and "Email Workflow" tabs
3. Fill out the forms and submit to test the Logic Apps

#### Option B: Direct API Testing
```powershell
# Test General Workflow
Invoke-RestMethod -Uri "YOUR_GENERAL_WORKFLOW_URL" `
  -Method Post -ContentType "application/json" `
  -Body '{"day":"Monday","temperature":75,"weather":"Sunny","mood":"excited"}'

# Test Email Workflow  
Invoke-RestMethod -Uri "YOUR_EMAIL_WORKFLOW_URL" `
  -Method Post -ContentType "application/json" `
  -Body '{"to":"test@example.com","subject":"Test","message":"Hello!","priority":"Normal"}'
```

## 🌐 Web Interface Features

- **Dual Workflow Support**: Test both Logic Apps from one interface
- **Real-time Response Display**: See JSON responses instantly
- **Request History**: Track all previous requests with timestamps
- **Email Validation**: Built-in validation for email workflows
- **Responsive Design**: Works on desktop and mobile devices
- **Tab Interface**: Clean separation between different workflows

## 📊 Monitoring & Management

- **Azure Portal**: Monitor workflow runs and performance
- **Application Insights**: View detailed telemetry and logs
- **Request History**: Local browser storage of test requests
- **Error Handling**: Comprehensive error reporting and display

## 🔧 Development

### Adding New Workflows
1. Create new Bicep template in `infra/` directory
2. Add workflow definition in `workflows/` directory
3. Update deployment scripts if needed
4. Add UI support in `website/` files

### Customizing the Web Interface
- **Styling**: Modify `website/styles.css`
- **Functionality**: Update `website/app.js` 
- **Layout**: Edit `website/index.html`

## 📈 Architecture

```
┌─────────────────┐    ┌──────────────────────┐    ┌─────────────────┐
│   Web Browser   │────│   Azure Logic Apps   │────│  Azure Storage  │
│  (Frontend UI)  │    │   (Consumption)      │    │   (State Mgmt)  │
└─────────────────┘    └──────────────────────┘    └─────────────────┘
         │                       │                           │
         │                       │                           │
         ▼                       ▼                           ▼
┌─────────────────┐    ┌──────────────────────┐    ┌─────────────────┐
│  Local Storage  │    │ Application Insights │    │  Resource Group │
│   (History)     │    │   (Monitoring)       │    │ (rg-logicapp-demo) │
└─────────────────┘    └──────────────────────┘    └─────────────────┘
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Azure Logic Apps team for the excellent platform
- Microsoft Azure documentation and samples
- Community contributors and feedback

---

**Powered by Azure Logic Apps** | **Created with ❤️ for demonstration purposes**