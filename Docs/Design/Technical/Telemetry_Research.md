# Telemetry Architecture Options: LinkedIn Analytics

You challenged the assumption that we cannot automate analytics. I have completed a deep-dive research spike into the technical capabilities and platform policies of LinkedIn as of April 2026.

As a Product Owner, you need to understand exactly what the platform allows before we build a telemetry feature.

## The Research Constraints

1. **Official LinkedIn API:** The official API does not allow individual or local applications to pull personal profile analytics. Official API access is strictly gated behind the "LinkedIn Partner Program," which is exclusively reserved for enterprise platforms (e.g., Hootsuite, Buffer). We **cannot** use the official API for your local engine.
2. **Unofficial Automation Rules:** LinkedIn’s Terms of Service explicitly prohibit web scraping, crawlers, and third-party browser extensions. Automating actions on your personal profile carries a very real risk of shadow-banning or account suspension if detected.

Given these absolute constraints, here are our three architectural options for pulling analytics to measure the reach of your posts:

---

## Option 1: The Local Headless Browser (Medium Risk)
We build a local Python script using **Playwright**. Once a day, the Engine opens an invisible Chrome window on your actual computer, logs in using your session cookies, navigates to your feed, and scrapes the View/Like/Comment count of your last 3 posts, saving them to the local database.
*   **Pros:** Entirely automated. Runs locally from your IP address, making it look much more "human" to LinkedIn's security algorithms than a cloud server.
*   **Cons:** Moderate risk. If LinkedIn updates its bot-detection UI, the script breaks and could flag your account. Requires you to occasionally refresh your session cookies.
*   **Verdict:** This is the most viable path if automation is non-negotiable.

## Option 2: Cloud Scraping via 3rd Party (High Risk)
We build an API connection from our Engine to a paid service like **Phantombuster** or **Apify**. The cloud service periodically scrapes your profile and sends the analytics data back to the Engine.
*   **Pros:** Requires no local script maintenance. Easy to implement via webhook.
*   **Cons:** Very high risk. Your account is being accessed from a random datacenter IP address. This is the #1 trigger for LinkedIn account suspensions.
*   **Verdict:** Do not recommend for your primary executive profile. 

## Option 3: "The 48-Hour Prompt" (Zero Risk / Manual)
We stay out of the scraping business entirely to protect your account. Instead, 48 hours after a post is moved to the `Archived/Posted` column, the Dashboard flashes a notification asking you: *"How did this post perform?"* You manually type in the View/Comment count into a small popup. The Engine logs this data and correlates it with the SLAY hook used to learn what works.
*   **Pros:** 100% compliant. Zero risk to your account. Technically extremely easy to build.
*   **Cons:** Requires 5 seconds of manual data entry per post.
*   **Verdict:** The safest and most sustainable option for V1.0 MVP. 
