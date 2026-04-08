# Commute AI: Smart Traffic Planning System

[![Google Cloud](https://img.shields.io/badge/Blog-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)](https://cloud.google.com/blog/products/ai-machine-learning/announcing-official-mcp-support-for-google-services)
[![Codelab](https://img.shields.io/badge/Codelab-58A55d.svg?style=for-the-badge&logo=devbox&logoColor=white)](https://codelabs.developers.google.com/adk-mcp-bigquery-maps#0)
[![Screencast](https://img.shields.io/badge/Screencast-%23FF0000.svg?style=for-the-badge&logo=YouTube&logoColor=white)](https://www.youtube.com/watch?v=wzccErUYhTI&t=1s)

This directory contains the data artifacts and infrastructure setup scripts for the **Multi-Agent AI Commute Planning System** powered by BigQuery & Google Maps MCP integration.  

## System Overview

This system demonstrates an AI Agent's ability to orchestrate enterprise data (BigQuery) and real-world geospatial context (Google Maps) to solve intelligent commute planning:

> **"What's the optimal time to leave for my commute to avoid traffic?"**

The agent autonomously analyzes historical traffic patterns in BigQuery and uses Google Maps to calculate optimal routes and provide real-time navigation. The system focuses on three key capabilities:

1.  **Traffic Pattern Analysis:** Analyze historical traffic data to identify congestion periods and trends (Macro Analysis).
2.  **Optimal Departure Time:** Recommend the best departure time with the lowest traffic congestion (Time Optimization).
3.  **Route Planning:** Calculate optimal routes using real-world geospatial data and provide Google Maps navigation (Route Navigation).

### Architecture Overview

The agent coordinates between two primary data sources:

- **BigQuery (mcp_traffic_data):** Stores historical traffic patterns, congestion data, and route analytics
- **Google Maps API:** Provides real-time route optimization, navigation, and location analysis

The agent processes user commute queries, analyzes traffic patterns from BigQuery, recommends optimal departure times, and generates interactive Google Maps navigation links for real-world travel.

## Repository Structure

```text
commute_ai/
├── data/                        # Historical traffic data and routes
│   ├── traffic_routes.csv       # Route and traffic pattern data
├── adk_agent/                   # AI Agent Application (ADK)
│   └── commute_ai/              # Agent module
│       ├── agent.py             # Traffic intelligence agent definition
│       └── tools.py             # MCP toolsets for BigQuery and Maps
├── smart-commute-ai/            # Enhanced commute planning features
│   ├── agent/                   # Agent coordination
│   ├── api/                     # API interface
│   ├── dataset/                 # Dataset management
│   ├── tools/                   # Custom tools
│   └── mcp-toolbox/             # MCP integration
├── setup/                       # Infrastructure setup scripts
│   ├── setup_bigquery.sh        # Script to provision BigQuery dataset
│   ├── setup_env.sh             # Script to set up environment variables
├── cleanup/                     # Infrastructure cleanup
│   ├── cleanup_env.sh           # Script to remove resources
├── requirements.txt             # Python dependencies
└── README.md                    # This documentation
```

## Prerequisites

*   **Google Cloud Project** with billing enabled.
*   **Google Cloud Shell** (Recommended) or a local terminal with the `gcloud` CLI installed.

## Deployment Guide

Follow these steps in **Google Cloud Shell** to provision the demo environment.

### 1. Clone the Repository
```bash
git clone https://github.com/google/mcp.git
cd mcp/examples/launchmybakery
```

### 2. Authenticate with Google Cloud

Run the following command to authenticate with your Google Cloud account. This is required for the ADK to access BigQuery.

```bash
gcloud config set project [YOUR-PROJECT-ID]
gcloud auth application-default login
```

Follow the prompts to complete the authentication process.

⚠️ Note: ADK does not automatically refresh your OAuth 2.0 token. If your chat session lasts more than 60 minutes, you may need to re-authenticate using the command above.

### 3. Configure Environment

Run the environment setup script. This script will:
*   Enable necessary Google Cloud APIs (Maps, BigQuery, remote MCP).
*   Create a restricted Google Maps Platform API Key.
*   Create a `.env` file with required environment variables.

```bash
chmod +x setup/setup_env.sh
./setup/setup_env.sh
```

### 4. Provision BigQuery

Run the setup script. This script automates the following:
*   Creates a Cloud Storage bucket.
*   Uploads the traffic data CSV files.
*   Creates the `mcp_traffic_data` BigQuery dataset.
*   Loads the data into BigQuery tables for traffic analysis.

```bash
chmod +x ./setup/setup_bigquery.sh
./setup/setup_bigquery.sh
```

### 5. Install ADK and Run Agent

Create a virtual environment, install the ADK, and run the agent.

```bash
# Create virtual environment
python3 -m venv .venv

# If the above fails, you may need to install python3-venv:
# apt update && apt install python3-venv

# Activate virtual environment
source .venv/bin/activate

# Install ADK
pip install google-adk==1.28.0

# Navigate to the app directory
cd adk_agent/

# Run the ADK web interface
adk web --allow_origins 'regex:https://.*\.cloudshell\.dev'
```

### 6. Chat with the Agent

Open the link provided by `adk web` in your browser. You can now chat with the agent and ask it questions about the bakery data.

**Sample Questions:**

*   "I’m looking to open my fourth bakery location in Los Angeles. I need a neighborhood with early activity. Find the zip code with the highest 'morning' foot traffic score."
*   "Can you search for 'Bakeries' in that zip code to see if it's saturated? If there are too many, check for 'Specialty Coffee' shops, so I can position myself near them to capture foot traffic."
*    "Okay and I want to position this as a premium brand. What is the maximum price being charged for a 'Sourdough Loaf' in the LA Metro area?"
*    "Now I want a revenue projection for December 2025. Look at my sales history and take data from my best performing store for the 'Sourdough Loaf'. Run a forecast for December 2025 to estimate the quantity I'll sell. Then, calculate the projected total revenue using just under the premium price we found (let's use $18)"
*    "That'll cover my rent. Lastly, let's verify logistics. Find the closest "Restaurant Depot" to the proposed area and make sure that drive time is under 30 minutes for daily restocking."

To abort the ADK session in Cloud Shell, press `Ctrl+C`.

### 7. Cleanup

To avoid incurring ongoing costs for BigQuery storage or other Google Cloud resources, you can run the cleanup script. This script will delete the BigQuery dataset, the Cloud Storage bucket, and the API keys created during setup. Navigate back to the root directory of the repository and run the following command:

```bash
chmod +x cleanup/cleanup_env.sh
./cleanup/cleanup_env.sh
```

## Data Logic & Narratives

The traffic data in this repository is structured to support commute planning scenarios and intelligent agent routing decisions.

| Dataset | Purpose | Data Logic |
| :--- | :--- | :--- |
| **`traffic_routes.csv`** | **Route Analysis**<br>Understanding commute patterns. | Contains historical traffic data across multiple routes, times of day, and days of week. Enables the agent to identify peak congestion windows and recommend optimal departure times. |
| **`mcp_traffic_data`** | **Traffic Intelligence**<br>Congestion identification. | BigQuery dataset storing time-series traffic metrics including speed, density, and incident data. The agent queries this to detect patterns and recommend the best departure windows for avoiding congestion. |
| **Maps API Integration** | **Route Optimization**<br>Real-world navigation. | Real-time route calculation and traffic-aware navigation. The agent uses this to suggest the most efficient routes and provide interactive Google Maps links for commuters. |

## Example Commute Planning Scenarios

The system is designed to handle these real-world commute planning scenarios:

- **Monday Morning Rush:** User asks for the best departure time for their regular Monday commute. The agent analyzes historical Monday traffic patterns and recommends a departure time that avoids peak congestion.
- **Weekly Office Planning:** User needs to plan commutes for an entire week with varying schedules. The agent generates day-by-day recommendations based on traffic patterns.
- **Route Optimization:** User has limited time to reach the office. The agent identifies the fastest available route considering current and historical traffic conditions.
- **Alternative Route Discovery:** Regular route is congested. The agent suggests backup routes with better traffic flow and provides time comparisons.
