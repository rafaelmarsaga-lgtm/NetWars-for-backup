extends Node

## ============================================================
## LevelDatabase.gd  —  NetWars
## All 8 level definitions: enemies, story dialogue,
## starting decks, educational content.
## ============================================================

const TOTAL_LEVELS := 10

var levels: Dictionary = {}

func _ready() -> void:
	_build_levels()

func get_level(id: int) -> Dictionary:
	return levels.get(id, {})

func _build_levels() -> void:

	# ============================================================
	# LEVEL 1 — SMISHING
	# ============================================================
	levels[1] = {
		"id": 1,
		"name": "Smishing Attack",
		"subtitle": "Day 1 — Your First Day on the Job",
		"threat_type": "smishing",
		"difficulty": "Beginner",
		"difficulty_color": Color(0.2, 0.9, 0.2),
		"icon": "📱",
		"enemy": {
			"name": "SMS Phisher Bot",
			"description": "An automated bot blasting fraudulent SMS messages to steal credentials and banking details.",
			"health": 60,
			"base_attack": 8,
			"defense": 2,
			"attack_pattern": ["basic_sms", "urgent_sms", "basic_sms", "credential_steal", "urgent_sms"],
			"attacks": {
				"basic_sms": {
					"damage": 8,
					"message": "The Phisher Bot fires off another convincing fake text message!",
					"proto": "That fake text was designed to look exactly like your real bank. Urgency and fear are their primary weapons."
				},
				"urgent_sms": {
					"damage": 12,
					"message": "URGENT MESSAGE! The scammer creates maximum panic: 'ACCOUNT SUSPENDED — ACT NOW!'",
					"effect": "confused",
					"proto": "Notice how they manufacture urgency? Panic makes people bypass rational thinking. Slow down — legitimate banks don't send threats via SMS."
				},
				"credential_steal": {
					"damage": 6,
					"message": "The Phisher Bot attempts to harvest your personal details through a fake form!",
					"effect": "drain_card",
					"proto": "Credential harvesting is the end goal of every smishing attack. They want your username, password, or banking details. Never provide these via a text link."
				}
			},
			"color": Color(0.85, 0.2, 0.2),
			"proto_intro": "BZZZT! Incoming alert! That SMS Phisher Bot is sending fake bank texts to thousands of people. It exploits TRUST and URGENCY to steal credentials. Use the right defence cards to shut it down!"
		},
		"story": [
			"🏢 Welcome to CyberShield Corp! It's your FIRST DAY as a Security Analyst.",
			"PROTO rolls over: 'Hi Agent! I'm PROTO, your AI mentor. Let's ease you in with something common.'",
			"Your work phone buzzes: 'URGENT — CyberShield HR: Verify your employee account NOW at bit.ly/cs-verify or lose payroll access!'",
			"PROTO: 'That's SMISHING — SMS phishing. Criminals send fake texts posing as employers, banks, or delivery services to steal info.'",
			"Red flags: urgency, a shortened link, and a threat. No real HR department asks you to verify accounts via random text. Pick the right defences!"
		],
		"starting_deck": [
			"report_sms", "verify_sender_sms", "block_number", "dont_click_links",
			"spam_filter", "contact_bank_directly", "report_sms", "dont_click_links",
			"verify_sender_sms", "click_link", "reply_with_info"
		],
		"available_cards": [
			"report_sms","verify_sender_sms","block_number",
			"dont_click_links","enable_2fa_basic","spam_filter","contact_bank_directly"
		],
		"victory_message": "Outstanding work! The Smishing Bot is defeated! You identified the fake urgency, refused to click the link, and reported the threat. In real life, you just protected yourself AND helped your carrier block this scammer for thousands of others. Share this knowledge!",
		"defeat_message": "The smisher got some information this time — but don't give up! In real life if you've been smished: 1) Contact your bank immediately 2) Change compromised passwords 3) Enable 2FA on all accounts 4) Report to your national cybercrime agency.",
		"learning_summary": "SMISHING uses fake SMS messages with urgency and fear. Always verify by calling your bank's official number. Never click links in unexpected texts. Enable spam filters and forward scams to 7726.",
		"tip": "💡 Forward spam texts to 7726 (SPAM) — this works on most US and UK carriers and helps block the number for everyone!"
	}

	# ============================================================
	# LEVEL 2 — PHISHING
	# ============================================================
	levels[2] = {
		"id": 2,
		"name": "Phishing Campaign",
		"subtitle": "Day 2 — The Inbox Trap",
		"threat_type": "phishing",
		"difficulty": "Beginner",
		"difficulty_color": Color(0.2, 0.9, 0.2),
		"icon": "📧",
		"enemy": {
			"name": "Email Phisher",
			"description": "A sophisticated email attacker using convincing spoofed domains and fake login pages to harvest credentials.",
			"health": 70,
			"base_attack": 10,
			"defense": 3,
			"attack_pattern": ["fake_urgency", "credential_harvest", "impersonate", "fake_urgency", "credential_harvest"],
			"attacks": {
				"fake_urgency": {
					"damage": 10,
					"message": "The Phisher escalates: 'Your account will be PERMANENTLY DELETED in 24 hours unless you act NOW!'",
					"proto": "Deadline pressure is a classic manipulation. Legitimate companies don't terminate accounts via threatening email with 24-hour countdowns."
				},
				"credential_harvest": {
					"damage": 15,
					"message": "The fake login page goes live — it looks EXACTLY like the real site!",
					"effect": "drain_energy",
					"proto": "Pixel-perfect fake login pages are trivial to create. The ONLY reliable way to know you're on the real site is to check the URL carefully or type it yourself."
				},
				"impersonate": {
					"damage": 8,
					"message": "The attacker now impersonates your CEO: 'This is an emergency request — reply immediately!'",
					"effect": "confused",
					"proto": "BEC (Business Email Compromise) uses executive impersonation. Always verify unusual requests from 'leadership' through a separate communication channel."
				}
			},
			"color": Color(0.5, 0.1, 0.85),
			"proto_intro": "Incoming phishing alert! This Email Phisher has crafted a convincing fake email from 'paypa1.com' — see that? The number 1 instead of the letter l! Subtle tricks like this fool millions of people. Analyse carefully before you act!"
		},
		"story": [
			"☀ Day 2 at CyberShield Corp. You're settling in.",
			"PROTO: 'Check your work inbox, Agent. Something just landed and it smells fishy.'",
			"From: 'IT-Helpdesk@cybershield-support.net' — 'Your VPN password expires in 1 HOUR. Reset here: secure-login-portal.net'",
			"PROTO: 'Classic PHISHING. Look closely — our real domain is cybershield.com, not cybershield-support.net. And IT never threatens you with one-hour deadlines.'",
			"Hover before you click, check the real sender, and never enter your password on a page you reached from an email link. Defend the inbox!"
		],
		"starting_deck": [
			"check_url","verify_sender_email","hover_before_click","report_phishing",
			"dont_enter_credentials","email_filter","check_url","verify_sender_email",
			"hover_before_click","click_suspicious_link","enter_password_phishing"
		],
		"available_cards": [
			"check_url","hover_before_click","report_phishing","email_filter",
			"verify_sender_email","dont_enter_credentials","use_password_manager"
		],
		"victory_message": "Brilliant! The Phishing attack is neutralised! You spotted the fake domain, refused to enter credentials, and reported the attack. Every phishing report helps protect others — your email provider uses these reports to train spam filters.",
		"defeat_message": "Credentials compromised this round! In real life: 1) Change the affected password immediately 2) Enable 2FA right now 3) Check for any suspicious account activity 4) Report the phishing email to your provider and IT team.",
		"learning_summary": "PHISHING uses fake emails with spoofed domains and fake urgency. Always check URLs carefully for misspellings. Never enter credentials on a page you reached via an email link. Use a password manager — it won't fill on fake sites.",
		"tip": "💡 A password manager like Bitwarden is phishing-resistant — it refuses to auto-fill credentials on sites it doesn't recognise as legitimate!"
	}

	# ============================================================
	# LEVEL 3 — BRUTE FORCE
	# ============================================================
	levels[3] = {
		"id": 3,
		"name": "Brute Force Attack",
		"subtitle": "Day 3 — Hammering the Gates",
		"threat_type": "brute_force",
		"difficulty": "Intermediate",
		"difficulty_color": Color(1.0, 0.8, 0.0),
		"icon": "🔨",
		"enemy": {
			"name": "Brute Force Bot",
			"description": "Automated cracking software testing thousands of password combinations per second against your account.",
			"health": 80,
			"base_attack": 12,
			"defense": 5,
			"attack_pattern": ["password_spray","dictionary_attack","password_spray","credential_stuff","dictionary_attack","password_spray"],
			"attacks": {
				"password_spray": {
					"damage": 12,
					"message": "The Bot sprays common passwords across multiple accounts simultaneously — 'password', '123456', 'letmein'...",
					"proto": "Password spraying tries common passwords against many accounts. It avoids lockouts by trying each password slowly. 'Unique password per account' defeats this entirely."
				},
				"dictionary_attack": {
					"damage": 15,
					"message": "Dictionary attack engaged! The bot runs through millions of known words, names, and combinations!",
					"effect": "drain_energy",
					"proto": "Dictionary attacks are far faster than pure brute force. Any real word, name, or simple substitution (p@ssw0rd) falls quickly. Use random passphrases instead."
				},
				"credential_stuff": {
					"damage": 10,
					"message": "Credential stuffing! The bot uses leaked username/password pairs from other data breaches!",
					"effect": "confused",
					"proto": "Billions of credentials from old breaches are freely available online. If you reuse passwords, ONE old breach compromises ALL your current accounts. Use unique passwords!"
				}
			},
			"color": Color(0.3, 0.3, 0.95),
			"proto_intro": "Security alert! A Brute Force Bot is hammering your account with 50,000 password attempts per minute! Your first line of defence is a strong, unique password — but we also need lockouts and MFA to truly stop this bot."
		},
		"story": [
			"⚠️ Day 3 — Your monitoring dashboard lights up RED.",
			"PROTO: 'Agent, the company login server is under attack — 50,000 password attempts per minute!'",
			"An automated bot is targeting the executive accounts, trying every common password and millions of leaked ones.",
			"PROTO: 'This is BRUTE FORCE. Weak or reused passwords fall in seconds. We need strong policies, lockouts, and MFA.'",
			"Lock this bot out before it cracks an admin account. Choose defences that make guessing mathematically impossible!"
		],
		"starting_deck": [
			"strong_password","account_lockout","mfa_advanced","rate_limiting",
			"captcha","monitor_logins","strong_password","account_lockout",
			"mfa_advanced","simple_password","same_password"
		],
		"available_cards": [
			"strong_password","account_lockout","mfa_advanced","rate_limiting",
			"captcha","password_manager_l3","monitor_logins"
		],
		"victory_message": "Brute Force Bot neutralised! Your layered defences — strong password + account lockout + MFA — made the attack mathematically futile. Go enable MFA on all your important accounts RIGHT NOW if you haven't already. It's the single most impactful thing you can do.",
		"defeat_message": "The bot cracked the password this time. Real-world recovery: 1) Change the password to something long and unique immediately 2) Enable MFA on the account 3) Check for any unauthorised activity 4) Use a password manager going forward.",
		"learning_summary": "BRUTE FORCE hammers passwords automatically. Defence: long unique passwords (use a manager!), Multi-Factor Authentication (renders stolen passwords useless), and account lockout policies that stop automated attempts.",
		"tip": "💡 Enable login alerts on important accounts — Gmail, Facebook, your bank. You'll get notified of any login from an unknown device or location!"
	}

	# ============================================================
	# LEVEL 4 — SOCIAL ENGINEERING
	# ============================================================
	levels[4] = {
		"id": 4,
		"name": "Social Engineering",
		"subtitle": "Day 4 — The Confident Caller",
		"threat_type": "social_engineering",
		"difficulty": "Intermediate",
		"difficulty_color": Color(1.0, 0.8, 0.0),
		"icon": "🎭",
		"enemy": {
			"name": "The Visher",
			"description": "A skilled human attacker using psychological manipulation — authority, urgency, and fear — to extract sensitive information.",
			"health": 85,
			"base_attack": 13,
			"defense": 5,
			"attack_pattern": ["authority_play","urgency_create","trust_build","fear_tactic","authority_play","urgency_create"],
			"attacks": {
				"authority_play": {
					"damage": 13,
					"message": "The Visher claims to be from 'Microsoft Security': 'We have detected a critical virus on your computer!'",
					"proto": "Authority impersonation exploits our instinct to obey experts. Microsoft, Apple, and Google NEVER cold-call users about computer problems. Ever. Full stop."
				},
				"urgency_create": {
					"damage": 16,
					"message": "ESCALATING URGENCY: 'Your computer is spreading viruses to others RIGHT NOW! You must act IMMEDIATELY!'",
					"effect": "confused",
					"proto": "Artificial urgency is manufactured to bypass your rational thinking. Real IT emergencies don't require you to act in seconds — you always have time to verify."
				},
				"trust_build": {
					"damage": 8,
					"message": "The Visher becomes friendly and empathetic: 'I know this is scary, I'm here to help you through this...'",
					"effect": "drain_card",
					"proto": "Rapport-building is used to lower your guard before the real request. Friendliness from an unknown caller is a technique, not a sign of trustworthiness."
				},
				"fear_tactic": {
					"damage": 14,
					"message": "Threat issued: 'If you don't cooperate NOW, we'll have to lock your account and involve law enforcement!'",
					"proto": "Fear tactics — threats of legal action, account closure, or arrest — are classic manipulation. Legitimate companies don't threaten customers via cold calls."
				}
			},
			"color": Color(0.1, 0.75, 0.4),
			"proto_intro": "This is a Visher — a Voice Phisher — and they're GOOD. They use psychology as their weapon: authority, urgency, fear, and false friendliness. The only defence is staying calm and verifying everything through official channels. Don't let emotion override your judgement!"
		},
		"story": [
			"📞 Day 4 — Your desk phone rings.",
			"A calm, friendly voice: 'Hi, this is David from Microsoft Azure Support. We have CyberShield Corp flagged for a critical breach.'",
			"'I just need your admin credentials so I can patch your cloud systems remotely. It's urgent — every minute the breach spreads.'",
			"PROTO: 'Stay calm, Agent. This is SOCIAL ENGINEERING — manipulation using authority, urgency, and fear. Microsoft and Azure NEVER cold-call for credentials.'",
			"Verify identity, refuse to share secrets, and call back through official channels. Don't let charm beat your training!"
		],
		"starting_deck": [
			"verify_identity","never_share_password","official_callback","security_awareness",
			"report_suspicious_call","least_privilege","verify_identity","never_share_password",
			"official_callback","security_awareness","share_password_it","comply_under_pressure"
		],
		"available_cards": [
			"verify_identity","never_share_password","official_callback",
			"security_awareness","report_suspicious_call","least_privilege"
		],
		"victory_message": "The Social Engineer is defeated! You stayed calm under pressure, refused to be manipulated, and verified through official channels. This one skill — 'verify before you comply' — protects against the vast majority of social engineering attacks.",
		"defeat_message": "The social engineer succeeded this time. Real-world response: 1) Change all potentially compromised passwords immediately 2) If remote access was granted, run antivirus and have IT check your machine 3) Report to your organisation's security team and your national cybercrime agency.",
		"learning_summary": "SOCIAL ENGINEERING exploits human psychology using urgency, authority, and fear. Always verify identities through official channels before complying. Real IT staff never need your password. Hang up and call back on official numbers.",
		"tip": "💡 Microsoft, Apple, Google, the IRS, and police do NOT cold-call you about computer infections, suspicious activity, or arrest warrants. These are always scams — hang up!"
	}

	# ============================================================
	# LEVEL 5 — RANSOMWARE
	# ============================================================
	levels[5] = {
		"id": 5,
		"name": "Ransomware Outbreak",
		"subtitle": "Day 5 — Files Held Hostage",
		"threat_type": "ransomware",
		"difficulty": "Advanced",
		"difficulty_color": Color(1.0, 0.5, 0.0),
		"icon": "🔒",
		"enemy": {
			"name": "CryptoLock Ransomware",
			"description": "Malicious software that encrypts all your files and demands cryptocurrency payment for the decryption key.",
			"health": 90,
			"base_attack": 15,
			"defense": 8,
			"attack_pattern": ["file_encrypt","spread","file_encrypt","ransom_demand","spread","file_encrypt","ransom_demand"],
			"attacks": {
				"file_encrypt": {
					"damage": 15,
					"message": "CryptoLock encrypts another batch of files! Documents, photos, videos — all becoming unreadable!",
					"effect": "drain_card",
					"proto": "Each encryption cycle is destroying more of your data. Speed of response matters enormously. Disconnecting from the network NOW stops it from spreading further."
				},
				"spread": {
					"damage": 12,
					"message": "The ransomware scans your network and starts infecting connected devices and shared drives!",
					"proto": "Network propagation is how ransomware turns one infected PC into a company-wide catastrophe. Immediate network disconnection is the critical first step."
				},
				"ransom_demand": {
					"damage": 8,
					"message": "☠️ A skull fills your screen: 'ALL YOUR FILES ARE ENCRYPTED. Pay 0.5 BTC ($2,000) within 72 hours or lose everything forever.'",
					"effect": "confused",
					"proto": "The ransom note is designed to create panic and a sense of no alternative. But you DO have alternatives: backups, antivirus tools, and law enforcement resources. Don't pay!"
				}
			},
			"color": Color(0.85, 0.4, 0.0),
			"proto_intro": "EMERGENCY! CryptoLock Ransomware is encrypting your files in real time! It entered through a phishing email attachment opened yesterday. Your BEST defence was having backups — if you do, ransomware has NO power over you. Let's fight back with everything we have!"
		},
		"story": [
			"🚨 Day 5 — EMERGENCY! Screens across the office turn red.",
			"A skull and a countdown timer appear on every monitor in CyberShield Corp.",
			"'ALL COMPANY FILES ENCRYPTED. Pay 5 Bitcoin in 72 hours or lose 10 years of data forever.'",
			"PROTO: 'RANSOMWARE, Agent! It probably came from a phishing attachment. The CEO is panicking on line 1.'",
			"Rules: DON'T pay (it funds criminals and rarely works), DISCONNECT to stop the spread, then RESTORE from backups. Save the company!"
		],
		"starting_deck": [
			"disconnect_network","restore_from_backup","run_antivirus","dont_pay_ransom",
			"security_patches","incident_response_plan","disconnect_network","restore_from_backup",
			"run_antivirus","pay_ransom","restart_infected_pc"
		],
		"available_cards": [
			"restore_from_backup","disconnect_network","run_antivirus",
			"security_patches","dont_pay_ransom","incident_response_plan"
		],
		"victory_message": "Ransomware defeated — files restored from backup! This is EXACTLY why the 3-2-1 backup rule exists. With clean backups, ransomware is just an inconvenience instead of a catastrophe. Set up automatic backups today — it literally takes 5 minutes and could save everything.",
		"defeat_message": "The ransomware won this round, but here's what you learn: BACKUPS ARE EVERYTHING. Set up today: Windows Backup, Mac Time Machine, plus one cloud copy (Google Drive, OneDrive, iCloud). Also: the FBI advises never paying ransoms — payment funds criminals and doesn't guarantee recovery.",
		"learning_summary": "RANSOMWARE encrypts your files and demands payment. Prevention: keep software patched, don't open suspicious attachments. Recovery depends entirely on BACKUPS. Follow the 3-2-1 rule: 3 copies, 2 media types, 1 off-site/cloud.",
		"tip": "💡 Set up automatic cloud backup RIGHT NOW. Google Drive, OneDrive, and iCloud all offer free storage. This 5-minute setup is your best insurance against ransomware!"
	}

	# ============================================================
	# LEVEL 6 — SQL INJECTION
	# ============================================================
	levels[6] = {
		"id": 6,
		"name": "SQL Injection",
		"subtitle": "Day 6 — The Database Breach",
		"threat_type": "sql_injection",
		"difficulty": "Advanced",
		"difficulty_color": Color(1.0, 0.5, 0.0),
		"icon": "💉",
		"enemy": {
			"name": "Database Infiltrator",
			"description": "An attacker exploiting unsanitised web form inputs to execute malicious SQL commands directly on your database.",
			"health": 95,
			"base_attack": 15,
			"defense": 10,
			"attack_pattern": ["auth_bypass","data_exfil","union_attack","auth_bypass","drop_table","data_exfil"],
			"attacks": {
				"auth_bypass": {
					"damage": 15,
					"message": "Username: admin'-- \nThe attacker bypasses your login entirely with a single SQL comment trick!",
					"proto": "The classic ' OR '1'='1 attack makes the SQL query always return true, bypassing authentication completely. This is why you never concatenate user input into SQL strings."
				},
				"data_exfil": {
					"damage": 12,
					"message": "UNION SELECT username, password FROM users -- The entire user database is being exfiltrated!",
					"effect": "drain_energy",
					"proto": "UNION attacks let attackers append their own SQL to extract data from any table. All user passwords, emails, and personal data can be dumped in seconds."
				},
				"union_attack": {
					"damage": 14,
					"message": "The attacker maps your entire database schema using information_schema queries!",
					"proto": "Once an attacker can run SQL, they first map your database structure using system tables. Then they know exactly what data exists and how to extract it."
				},
				"drop_table": {
					"damage": 20,
					"message": "'; DROP TABLE users; --   ...your user database is GONE!",
					"effect": "drain_card",
					"proto": "The famous 'Little Bobby Tables' attack from XKCD! SQL injection can destroy data, not just steal it. Input validation and prepared statements make this structurally impossible."
				}
			},
			"color": Color(0.2, 0.85, 0.85),
			"proto_intro": "Technical threat alert! This attacker is exploiting a web form that doesn't validate input. They're typing SQL commands INTO your login form and the database is executing them! The fix is fundamental: never trust user input, and always use prepared statements."
		},
		"story": [
			"🚨 Day 6 — The intrusion detection system flags the customer web portal.",
			"PROTO: 'Agent, someone typed  \' OR \'1\'=\'1\'--  into our login form... and it WORKED. They're in without a password.'",
			"The attacker is now pulling the entire customer database through the company's own web form.",
			"PROTO: 'This is SQL INJECTION — malicious database commands smuggled through input fields. It's an OWASP Top 10 risk for 15+ years.'",
			"Validate input, use prepared statements, and lock down database permissions. Seal the breach!"
		],
		"starting_deck": [
			"input_validation","prepared_statements","waf","least_privilege_db",
			"error_handling","security_testing","input_validation","prepared_statements",
			"waf","least_privilege_db","input_validation"
		],
		"available_cards": [
			"input_validation","prepared_statements","waf",
			"least_privilege_db","error_handling","security_testing"
		],
		"victory_message": "SQL Injection neutralised! You implemented the correct defences that every web application should have: input validation, prepared statements, and least privilege. These aren't optional extras — they're the absolute baseline of secure web development.",
		"defeat_message": "The database was infiltrated. SQL injection is still one of the most common web vulnerabilities. Key defences every developer must implement: 1) Parameterised queries (never concatenate user input) 2) Input validation 3) Least privilege database accounts 4) Error handling that doesn't expose schema information.",
		"learning_summary": "SQL INJECTION lets attackers run database commands via web forms. Prevention: always use prepared statements/parameterised queries, validate all input, give database users minimal permissions, hide error details from users.",
		"tip": "💡 SQL injection has been in the OWASP Top 10 most critical web security risks for over 15 years. If you build websites, prepared statements are non-negotiable!"
	}

	# ============================================================
	# LEVEL 7 — MAN IN THE MIDDLE
	# ============================================================
	levels[7] = {
		"id": 7,
		"name": "Man-in-the-Middle",
		"subtitle": "Day 7 — Intercepted",
		"threat_type": "mitm",
		"difficulty": "Advanced",
		"difficulty_color": Color(1.0, 0.5, 0.0),
		"icon": "👤",
		"enemy": {
			"name": "Network Interceptor",
			"description": "An attacker who has positioned themselves between you and the internet, reading and potentially modifying all your traffic.",
			"health": 100,
			"base_attack": 16,
			"defense": 12,
			"attack_pattern": ["evil_twin","intercept","ssl_strip","evil_twin","session_hijack","intercept","ssl_strip"],
			"attacks": {
				"evil_twin": {
					"damage": 14,
					"message": "A fake WiFi hotspot named 'CoffeeShop_Free_WiFi' appears — identical to the real one. Your device auto-connects!",
					"effect": "confused",
					"proto": "Evil Twin attacks create a fake access point with the same name as a legitimate one. Your device connects automatically. Always verify WiFi networks with staff before connecting."
				},
				"intercept": {
					"damage": 16,
					"message": "The interceptor is silently reading ALL your unencrypted network traffic — emails, browsing, login forms!",
					"proto": "Unencrypted HTTP traffic is like sending postcards — anyone handling them can read every word. HTTPS is like a sealed envelope. Always look for that padlock!"
				},
				"ssl_strip": {
					"damage": 20,
					"message": "SSL Stripping attack! The interceptor downgrades your HTTPS connection to HTTP — silently removing your encryption!",
					"effect": "drain_energy",
					"proto": "SSL stripping converts secure HTTPS to unencrypted HTTP without you noticing. A VPN prevents this — traffic is encrypted at the device level before leaving your network."
				},
				"session_hijack": {
					"damage": 18,
					"message": "Your authentication session token is stolen! The attacker is now impersonating you on all your logged-in websites!",
					"proto": "Session tokens are stolen from unencrypted connections. The attacker can then use your sessions without needing your password. HTTPS and VPN prevent this entirely."
				}
			},
			"color": Color(0.6, 0.0, 0.65),
			"proto_intro": "Network security threat! You're at a café and the attacker has set up a fake WiFi hotspot. Your device connected to theirs instead of the real router. Every packet you send passes through their machine. Encryption is your only weapon — they can intercept anything, but encrypted data is useless to them!"
		},
		"story": [
			"☕ Day 7 — A junior employee says their banking app is 'acting weird' on the office WiFi.",
			"PROTO: 'Agent, my network scan found a ROGUE access point. Someone in the building cloned our WiFi name.'",
			"Staff devices are auto-connecting to the attacker's hotspot — every packet flows through their laptop first.",
			"PROTO: 'This is a MAN-IN-THE-MIDDLE attack. They can read anything unencrypted — emails, passwords, banking.'",
			"Encryption is your weapon: HTTPS, VPN, certificate checks. Encrypted data is useless noise to them. Shut it down!"
		],
		"starting_deck": [
			"use_https","use_vpn","certificate_validation","end_to_end_encryption",
			"avoid_public_wifi","secure_dns","use_https","use_vpn",
			"certificate_validation","end_to_end_encryption","ignore_cert_warning","use_public_wifi_no_vpn"
		],
		"available_cards": [
			"use_https","use_vpn","certificate_validation",
			"end_to_end_encryption","avoid_public_wifi","secure_dns"
		],
		"victory_message": "Man-in-the-Middle defeated! Your encryption made all intercepted data completely unreadable. Encrypted traffic looks like random noise to the attacker — they got nothing useful. Remember: always use HTTPS and a VPN on public networks.",
		"defeat_message": "The MitM attacker captured your session. Key lessons: 1) Always use HTTPS (look for the padlock) 2) Use a VPN on any public WiFi 3) Never ignore certificate warnings 4) Use Signal or WhatsApp for sensitive communications. Your mobile data connection is far safer than public WiFi.",
		"learning_summary": "MAN-IN-THE-MIDDLE attacks intercept network traffic. Defences: always use HTTPS (encryption at browser level), use a VPN on public networks (encrypts ALL traffic), never ignore certificate warnings, use end-to-end encrypted messaging apps.",
		"tip": "💡 ProtonVPN has a completely free tier with no data limits. Install it on your phone now and enable it whenever you use public WiFi. Takes 2 minutes!"
	}

	# ============================================================
	# LEVEL 8 — DDoS
	# ============================================================
	levels[8] = {
		"id": 8,
		"name": "DDoS Assault",
		"subtitle": "Day 8 — The Server Siege",
		"threat_type": "ddos",
		"difficulty": "Expert",
		"difficulty_color": Color(1.0, 0.15, 0.15),
		"icon": "💥",
		"enemy": {
			"name": "The Botnet Army",
			"description": "Millions of infected computers worldwide, coordinated by a criminal to flood your servers and take your services offline.",
			"health": 120,
			"base_attack": 18,
			"defense": 15,
			"attack_pattern": ["volume_flood","amplification","volume_flood","app_layer","amplification","volume_flood","app_layer","volume_flood"],
			"attacks": {
				"volume_flood": {
					"damage": 18,
					"message": "VOLUMETRIC FLOOD! 1.2 Tbps of traffic hits your servers — bandwidth completely saturated!",
					"proto": "Volumetric attacks overwhelm raw bandwidth. Individual defence is impossible at this scale — you need CDN infrastructure designed to absorb terabit-scale attacks."
				},
				"amplification": {
					"damage": 22,
					"message": "DNS Amplification! Small requests are being reflected and amplified into MASSIVE traffic spikes!",
					"effect": "drain_energy",
					"proto": "DNS amplification uses open resolvers to multiply small requests by 50-70x. Attackers can generate huge volumes with minimal resources. CDN scrubbing centres filter this."
				},
				"app_layer": {
					"damage": 16,
					"message": "Layer 7 Application Attack! Sophisticated HTTP requests overwhelm your application server, not just your network!",
					"effect": "drain_card",
					"proto": "Application-layer attacks are harder to filter because they look like legitimate traffic. Rate limiting and behavioural analysis distinguish real users from bots."
				}
			},
			"color": Color(0.95, 0.5, 0.0),
			"proto_intro": "MAXIMUM THREAT LEVEL! This is the Botnet Army — millions of compromised computers worldwide targeting YOUR servers. No single machine can withstand this alone. You need distributed infrastructure, smart filtering, and a solid incident response plan. This is the final test of everything you've learned!"
		},
		"story": [
			"🚨 Day 8 — CyberShield's website and customer portal are DOWN.",
			"PROTO: 'Agent, traffic is at 50,000% of normal! Millions of requests from 147 countries are flooding our servers.'",
			"A competitor appears to have rented a 2-million-device botnet to knock the company offline during a product launch.",
			"PROTO: 'This is a DDoS — Distributed Denial of Service. No single server survives this alone; we need distributed defences.'",
			"CDN protection, rate limiting, traffic filtering, and your incident response plan. Get the company back online!"
		],
		"starting_deck": [
			"rate_limiting_ddos","cdn_protection","traffic_analysis","ip_blacklisting",
			"incident_response","load_balancer","upstream_filtering","rate_limiting_ddos",
			"cdn_protection","traffic_analysis","ignore_traffic","reboot_server"
		],
		"available_cards": [
			"rate_limiting_ddos","cdn_protection","traffic_analysis",
			"ip_blacklisting","incident_response","load_balancer","upstream_filtering"
		],
		"victory_message": "The botnet is repelled and CyberShield is back online! You deflected millions of requests using CDN protection and smart filtering. But threat intelligence is picking up something far worse on the horizon... Two more days to go, Agent.",
		"defeat_message": "The DDoS won this round, but the lesson is clear: individual defence against a botnet requires distributed infrastructure. Real solutions: CDN providers like Cloudflare (free!), ISP-level upstream filtering, and load balancers. Plan your response BEFORE an attack — every minute of preparation saves hours of recovery.",
		"learning_summary": "DDoS ATTACKS flood servers with traffic from millions of sources. Individual defence is impossible — use CDN services with built-in DDoS protection (Cloudflare's free tier!), rate limiting, and have an incident response plan. Preparation before an attack is everything.",
		"tip": "💡 Cloudflare offers FREE DDoS protection for any website. If you run a website, enable it today at cloudflare.com — it takes 20 minutes and stops most DDoS attacks automatically!"
	}

	# ============================================================
	# DAY 9 — CREDENTIAL STUFFING
	# ============================================================
	levels[9] = {
		"id": 9,
		"name": "Credential Stuffing",
		"subtitle": "Day 9 — Stolen Keys",
		"threat_type": "credential_stuffing",
		"difficulty": "Expert",
		"difficulty_color": Color(1.0, 0.15, 0.15),
		"icon": "🔑",
		"enemy": {
			"name": "The Credential Harvester",
			"description": "An attacker armed with billions of real username/password pairs leaked from other companies' breaches, testing them against your systems.",
			"health": 110,
			"base_attack": 17,
			"defense": 12,
			"attack_pattern": ["breach_replay","account_takeover","breach_replay","lateral_move","account_takeover","breach_replay"],
			"attacks": {
				"breach_replay": {
					"damage": 17,
					"message": "The Harvester replays leaked credentials from a 2019 mega-breach against your staff logins!",
					"proto": "Credential stuffing reuses REAL passwords leaked elsewhere. If your staff reuse passwords, one old breach unlocks your whole company."
				},
				"account_takeover": {
					"damage": 20,
					"message": "An employee who reused their password just had their account taken over!",
					"effect": "drain_energy",
					"proto": "Account takeover is the goal. MFA stops it cold — even a correct password fails without the second factor."
				},
				"lateral_move": {
					"damage": 15,
					"message": "Using one cracked account, the attacker pivots toward the admin systems!",
					"effect": "confused",
					"proto": "Lateral movement: attackers hop from a low-value account to high-value ones. Unique passwords + MFA contain the damage."
				}
			},
			"color": Color(0.85, 0.45, 0.0),
			"proto_intro": "Day 9, Agent. This isn't brute force — the attacker already HAS real passwords, leaked from other companies' breaches. Your users who reuse passwords are the weak link. We need breach monitoring, unique passwords, and MFA everywhere!"
		},
		"story": [
			"🔑 Day 9 — Thousands of login alerts flood in, but PROTO looks worried.",
			"PROTO: 'Agent, this isn't brute force. These attempts use REAL passwords — leaked from other companies' breaches.'",
			"The attacker is testing billions of stolen username/password pairs, betting your staff reused passwords elsewhere.",
			"PROTO: 'This is CREDENTIAL STUFFING. The fix isn't a stronger lock — it's making sure stolen keys from other doors don't open ours.'",
			"Deploy breach monitoring, enforce unique passwords, and turn on MFA everywhere. A stolen password becomes useless!"
		],
		"starting_deck": [
			"mfa_all","unique_passwords","breach_monitoring","password_manager_l3",
			"credential_alert","monitor_logins","mfa_all","unique_passwords",
			"breach_monitoring","same_password","simple_password"
		],
		"available_cards": [
			"mfa_all","unique_passwords","breach_monitoring",
			"password_manager_l3","credential_alert","monitor_logins"
		],
		"victory_message": "Credential Harvester shut down! By enforcing unique passwords and MFA, you made billions of stolen credentials worthless. Tell everyone you know: check haveibeenpwned.com and never reuse passwords. This single habit stops most account takeovers.",
		"defeat_message": "Reused passwords let the attacker in. The fix is simple but powerful: 1) Use a unique password for EVERY account 2) Enable MFA everywhere 3) Check haveibeenpwned.com to see if your accounts were in known breaches 4) Use a password manager so unique passwords are effortless.",
		"learning_summary": "CREDENTIAL STUFFING uses real passwords leaked from other breaches. Defence: unique passwords per site (a password manager makes this easy), MFA everywhere, and breach-monitoring services like Have I Been Pwned.",
		"tip": "💡 Visit haveibeenpwned.com right now and enter your email — it tells you for free if your accounts appeared in any known data breach!"
	}

	# ============================================================
	# DAY 10 — ADVANCED PERSISTENT THREAT (FINALE)
	# ============================================================
	levels[10] = {
		"id": 10,
		"name": "Advanced Persistent Threat",
		"subtitle": "Day 10 — The Shadow in the System",
		"threat_type": "apt",
		"difficulty": "Nightmare",
		"difficulty_color": Color(0.85, 0.0, 0.45),
		"icon": "👁",
		"enemy": {
			"name": "Shadow APT Group",
			"description": "A patient, state-sponsored hacking group that has quietly lived inside the network for months, slowly exfiltrating data while avoiding detection.",
			"health": 135,
			"base_attack": 19,
			"defense": 16,
			"attack_pattern": ["stealth_exfil","persistence","privilege_escalation","stealth_exfil","cover_tracks","privilege_escalation","persistence"],
			"attacks": {
				"stealth_exfil": {
					"damage": 19,
					"message": "The APT siphons sensitive data through encrypted channels, blending in with normal traffic!",
					"proto": "APTs are PATIENT. They steal data slowly to avoid tripping alarms. Network monitoring and anomaly detection are how you spot them."
				},
				"persistence": {
					"damage": 16,
					"message": "Even after you close one door, the attacker re-enters through a hidden backdoor planted months ago!",
					"effect": "drain_card",
					"proto": "Persistence is the 'P' in APT. They plant multiple backdoors. You must hunt them ALL — threat hunting and forensics are essential."
				},
				"privilege_escalation": {
					"damage": 22,
					"message": "The attacker escalates to domain-admin, gaining the keys to the entire kingdom!",
					"effect": "drain_energy",
					"proto": "Privilege escalation turns a foothold into total control. Least privilege and network segmentation limit how far they can climb."
				},
				"cover_tracks": {
					"damage": 14,
					"message": "The intruder deletes logs and erases evidence to stay hidden!",
					"effect": "confused",
					"proto": "Covering tracks is why APTs go undetected for months. Tamper-proof, centralised logging defeats this."
				}
			},
			"color": Color(0.55, 0.0, 0.55),
			"proto_intro": "Day 10. The final test, Agent. Threat intelligence just confirmed our nightmare: a nation-state APT has been INSIDE our network for THREE MONTHS, quietly stealing data. This enemy is patient, skilled, and hidden. You'll need EVERYTHING you've learned. Hunt them down!"
		},
		"story": [
			"👁 Day 10 — Week two begins, and PROTO's voice is grave.",
			"PROTO: 'Agent... threat intelligence confirmed it. A nation-state APT has been inside our network for THREE MONTHS.'",
			"They've been quietly stealing data, planting backdoors, and erasing their tracks — avoiding every alarm.",
			"PROTO: 'This is an ADVANCED PERSISTENT THREAT. The most dangerous adversary there is. Patient, funded, and hidden.'",
			"Threat hunting, network segmentation, forensics, tamper-proof logging, zero trust — use it all. This is the ultimate test. Make CyberShield safe!"
		],
		"starting_deck": [
			"threat_hunting","network_segmentation","zero_trust","log_analysis",
			"incident_response","forensics","threat_hunting","network_segmentation",
			"zero_trust","log_analysis","forensics"
		],
		"available_cards": [
			"threat_hunting","network_segmentation","zero_trust",
			"log_analysis","incident_response","forensics"
		],
		"victory_message": "🎉🎉🎉 CHAMPION! THE SHADOW APT IS EXPELLED! 🎉🎉🎉\n\nYou've completed ALL 10 days at CyberShield Corp! From smishing on Day 1 to a nation-state APT on Day 10, you mastered every threat. You started as a nervous new hire — now you're a battle-tested Security Analyst.\n\nThe real mission continues beyond this game: share what you've learned. Every person you teach is one less victim. The most vulnerable people are non-technical users — and YOU can protect them. Welcome to the team, Agent. 🛡️",
		"defeat_message": "The APT slipped away this time — but that's the nature of advanced threats. Real defence against APTs: continuous threat hunting, network segmentation (so one breach can't reach everything), zero-trust architecture, tamper-proof centralised logging, and digital forensics. Defence in depth is the only answer. Regroup and try again!",
		"learning_summary": "ADVANCED PERSISTENT THREATS are patient, well-funded attackers who hide for months. Defence requires DEPTH: threat hunting, network segmentation, zero-trust architecture, tamper-proof logging, and forensic readiness. No single tool stops an APT — layered defence does.",
		"tip": "💡 The core lesson of all 10 days: there's no single magic defence. Layered habits — strong passwords, MFA, skepticism, backups, updates — protect you against almost everything. Stay curious, stay cautious!"
	}

