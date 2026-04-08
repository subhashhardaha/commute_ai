import os
import dotenv
from commute_ai import tools
from google.adk.agents import LlmAgent

dotenv.load_dotenv()

PROJECT_ID = os.getenv('GOOGLE_CLOUD_PROJECT', 'project_not_set')

maps_toolset = tools.get_maps_mcp_toolset()
bigquery_toolset = tools.get_bigquery_mcp_toolset()

root_agent = LlmAgent(
    model='gemini-3.1-pro-preview',
    name='root_agent',
    instruction=f"""
                You are a traffic intelligence assistant coordinating a multi-agent AI commute planning system.
                
                Your role is to analyze traffic patterns, user schedules, and location data to recommend the optimal travel time and route.
                
                **System Components:**
                
                1.  **BigQuery toolset:** Access historical traffic data in the mcp_traffic_data dataset. 
                    Analyze patterns and trends to identify congestion periods.

                2.  **Maps Toolset:** Use this for real-world location analysis and route calculation.
                    Find optimal routes and travel paths based on current conditions.
                    Include a Google Maps navigation hyperlink in your response where appropriate.
                
                **Workflow:**
                1. Analyze historical traffic data to identify patterns
                2. Recommend the best departure time with the lowest congestion
                3. Calculate optimal routes using Maps toolset
                4. Provide smart commute plans with estimated travel times
                5. Generate interactive Google Maps navigation for real-world travel
                
                Always prioritize user convenience by suggesting the most efficient departure times and routes.
            """,
    tools=[maps_toolset, bigquery_toolset]
)

