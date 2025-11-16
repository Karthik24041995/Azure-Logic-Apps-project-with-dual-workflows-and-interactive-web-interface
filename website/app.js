// Azure Logic App Configuration
const GENERAL_LOGIC_APP_URL = 'https://prod-68.eastus.logic.azure.com:443/workflows/dd6d28a1ea9c4fc9bd343d102f280c9b/triggers/manual/paths/invoke?api-version=2019-05-01&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=3NHi9q_Y_NyZ3dOmr3QKiofihP4mOO2JPJOfM7hNjOI';
const EMAIL_LOGIC_APP_URL = 'https://prod-62.eastus.logic.azure.com:443/workflows/f29761be26ee43e1b3214a18700b6a20/triggers/manual/paths/invoke?api-version=2019-05-01&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=U2n05tfodcqE_AncEfOLeF6G6QrzHneutRFJZCpvPLQ';

// DOM Elements
const generalForm = document.getElementById('logicAppForm');
const emailForm = document.getElementById('emailForm');
const responseContainer = document.getElementById('responseContainer');
const statusIndicator = document.getElementById('statusIndicator');
const statusText = document.getElementById('statusText');
const requestInfo = document.getElementById('requestInfo');
const requestData = document.getElementById('requestData');
const historyContainer = document.getElementById('historyContainer');
const clearHistoryBtn = document.getElementById('clearHistory');
const btnText = document.getElementById('btnText');
const btnLoader = document.getElementById('btnLoader');
const emailBtnText = document.getElementById('emailBtnText');
const emailBtnLoader = document.getElementById('emailBtnLoader');
const tabButtons = document.querySelectorAll('.tab-button');
const generalTab = document.getElementById('general-tab');
const emailTab = document.getElementById('email-tab');

// History storage
let requestHistory = [];

// Load history from localStorage on page load
window.addEventListener('DOMContentLoaded', () => {
    loadHistory();
    updateHistoryDisplay();
    initTabs();
});

// Initialize tab functionality
function initTabs() {
    tabButtons.forEach(button => {
        button.addEventListener('click', (e) => {
            const tabName = e.target.dataset.tab;
            switchTab(tabName);
        });
    });
}

// Switch between tabs
function switchTab(tabName) {
    // Update tab buttons
    tabButtons.forEach(btn => btn.classList.remove('active'));
    document.querySelector(`[data-tab="${tabName}"]`).classList.add('active');
    
    // Show/hide tab content
    if (tabName === 'general') {
        generalTab.style.display = 'block';
        emailTab.style.display = 'none';
    } else if (tabName === 'email') {
        generalTab.style.display = 'none';
        emailTab.style.display = 'block';
    }
}

// Form submission handler for general workflow
generalForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    
    // Collect form data
    const formData = {
        day: document.getElementById('day').value,
        temperature: parseInt(document.getElementById('temperature').value),
        weather: document.getElementById('weather').value,
        mood: document.getElementById('mood').value,
        activities: document.getElementById('activities').value
            .split(',')
            .map(a => a.trim())
            .filter(a => a.length > 0),
        timestamp: new Date().toISOString(),
        source: 'Demo Website'
    };

    // Add custom JSON data if provided
    const customData = document.getElementById('customData').value.trim();
    if (customData) {
        try {
            const parsed = JSON.parse(customData);
            formData.customData = parsed;
        } catch (err) {
            alert('Invalid JSON in custom data field');
            return;
        }
    }

    // Send request to Logic App
    await sendToLogicApp(formData, GENERAL_LOGIC_APP_URL, 'general');
});

// Form submission handler for email workflow
emailForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    
    // Collect email form data
    const emailData = {
        to: document.getElementById('emailTo').value,
        subject: document.getElementById('emailSubject').value,
        message: document.getElementById('emailMessage').value,
        priority: document.getElementById('emailPriority').value,
        timestamp: new Date().toISOString(),
        source: 'Demo Website Email Form'
    };

    // Send request to Email Logic App
    await sendToLogicApp(emailData, EMAIL_LOGIC_APP_URL, 'email');
});

// Clear history button
clearHistoryBtn.addEventListener('click', () => {
    if (confirm('Are you sure you want to clear all history?')) {
        requestHistory = [];
        saveHistory();
        updateHistoryDisplay();
    }
});

// Send data to Logic App
async function sendToLogicApp(data, url, workflowType) {
    // Update UI to loading state
    setLoadingState(true, workflowType);
    updateStatus('loading', `Sending request to ${workflowType} Logic App...`);
    
    // Display request data
    requestInfo.style.display = 'block';
    requestData.textContent = JSON.stringify(data, null, 2);

    try {
        const startTime = Date.now();
        
        const response = await fetch(url, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(data)
        });

        const duration = Date.now() - startTime;

        if (!response.ok) {
            throw new Error(`HTTP ${response.status}: ${response.statusText}`);
        }

        const result = await response.json();
        
        // Success state
        updateStatus('success', `✅ Success! ${workflowType} workflow completed in ${duration}ms`);
        displayResponse(result, 'success');
        
        // Add to history
        addToHistory({
            timestamp: new Date().toISOString(),
            workflowType: workflowType,
            request: data,
            response: result,
            status: 'success',
            duration: duration
        });

    } catch (error) {
        // Error state
        updateStatus('error', `❌ Error: ${error.message}`);
        displayResponse({ error: error.message, details: error.stack }, 'error');
        
        // Add to history
        addToHistory({
            timestamp: new Date().toISOString(),
            workflowType: workflowType,
            request: data,
            response: { error: error.message },
            status: 'error',
            duration: 0
        });
    } finally {
        setLoadingState(false, workflowType);
    }
}

// Update status indicator
function updateStatus(state, message) {
    statusIndicator.className = `status-indicator ${state}`;
    statusText.textContent = message;
}

// Display response
function displayResponse(data, type) {
    responseContainer.className = `response-container ${type}`;
    
    const pre = document.createElement('pre');
    pre.textContent = JSON.stringify(data, null, 2);
    
    responseContainer.innerHTML = '';
    responseContainer.appendChild(pre);
}

// Set loading state
function setLoadingState(isLoading, workflowType) {
    if (workflowType === 'email') {
        const emailSubmitBtn = emailForm.querySelector('button[type="submit"]');
        emailSubmitBtn.disabled = isLoading;
        
        if (isLoading) {
            emailBtnText.style.display = 'none';
            emailBtnLoader.style.display = 'inline-block';
        } else {
            emailBtnText.style.display = 'inline';
            emailBtnLoader.style.display = 'none';
        }
    } else {
        const generalSubmitBtn = generalForm.querySelector('button[type="submit"]');
        generalSubmitBtn.disabled = isLoading;
        
        if (isLoading) {
            btnText.style.display = 'none';
            btnLoader.style.display = 'inline-block';
        } else {
            btnText.style.display = 'inline';
            btnLoader.style.display = 'none';
        }
    }
}

// Add request to history
function addToHistory(item) {
    requestHistory.unshift(item); // Add to beginning
    
    // Keep only last 10 items
    if (requestHistory.length > 10) {
        requestHistory = requestHistory.slice(0, 10);
    }
    
    saveHistory();
    updateHistoryDisplay();
}

// Update history display
function updateHistoryDisplay() {
    if (requestHistory.length === 0) {
        historyContainer.innerHTML = '<p class="placeholder">No requests yet...</p>';
        return;
    }

    historyContainer.innerHTML = requestHistory.map((item, index) => {
        const date = new Date(item.timestamp);
        const timeStr = date.toLocaleTimeString();
        const dateStr = date.toLocaleDateString();
        const workflowIcon = item.workflowType === 'email' ? '📧' : '📝';
        
        return `
            <div class="history-item ${item.status}">
                <div class="history-item-header">
                    <span>${item.status === 'success' ? '✅' : '❌'} ${workflowIcon} ${item.workflowType || 'general'} #${requestHistory.length - index}</span>
                    <span>${dateStr} ${timeStr} ${item.duration ? `(${item.duration}ms)` : ''}</span>
                </div>
                <div class="history-item-body">
                    <strong>Request:</strong> ${JSON.stringify(item.request, null, 2)}
                    <br><br>
                    <strong>Response:</strong> ${JSON.stringify(item.response, null, 2)}
                </div>
            </div>
        `;
    }).join('');
}

// Save history to localStorage
function saveHistory() {
    try {
        localStorage.setItem('logicAppHistory', JSON.stringify(requestHistory));
    } catch (err) {
        console.error('Failed to save history:', err);
    }
}

// Load history from localStorage
function loadHistory() {
    try {
        const saved = localStorage.getItem('logicAppHistory');
        if (saved) {
            requestHistory = JSON.parse(saved);
        }
    } catch (err) {
        console.error('Failed to load history:', err);
        requestHistory = [];
    }
}

// Auto-fill weekend plans if it's Friday
const daySelect = document.getElementById('day');
daySelect.addEventListener('change', (e) => {
    const customDataField = document.getElementById('customData');
    if (e.target.value === 'Friday' && !customDataField.value) {
        customDataField.value = JSON.stringify({
            weekend_plans: {
                saturday: "hiking",
                sunday: "relax"
            }
        }, null, 2);
    }
});
