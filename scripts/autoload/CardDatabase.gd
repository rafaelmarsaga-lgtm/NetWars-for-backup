extends Node

## ============================================================
## CardDatabase.gd  —  NetWars
## All card data for every level.
## Cards are knowledge-based: effectiveness against a threat
## type determines damage, NOT arbitrary numbers.
## ============================================================

# ---- Card type constants ----
const TYPE_COUNTER    = "counter"      # Directly fights the threat
const TYPE_PREVENTION = "prevention"   # Blocks or reduces incoming damage
const TYPE_DETECTION  = "detection"    # Reveals info; draws cards
const TYPE_RECOVERY   = "recovery"     # Heals / removes debuffs
const TYPE_TRAP       = "trap"         # Bad habits — hurts the player!

# ---- Threat type keys (must match LevelDatabase threat_type) ----
const T_SMISHING   = "smishing"
const T_PHISHING   = "phishing"
const T_BRUTE      = "brute_force"
const T_SOCIAL     = "social_engineering"
const T_RANSOM     = "ransomware"
const T_SQLI       = "sql_injection"
const T_MITM       = "mitm"
const T_DDOS       = "ddos"
const T_CREDSTUFF  = "credential_stuffing"
const T_APT        = "apt"

var all_cards: Dictionary = {}

func _ready() -> void:
	_load_smishing_cards()
	_load_phishing_cards()
	_load_brute_force_cards()
	_load_social_cards()
	_load_ransomware_cards()
	_load_sqli_cards()
	_load_mitm_cards()
	_load_ddos_cards()
	_load_credstuff_cards()
	_load_apt_cards()

# ------------------------------------------------------------------ #
#  Public API
# ------------------------------------------------------------------ #
func get_card(id: String) -> Dictionary:
	return all_cards.get(id, {})

func get_starting_deck(level_id: int) -> Array:
	var level = LevelDatabase.get_level(level_id)
	var deck: Array = []
	for cid in level.get("starting_deck", []):
		var c = get_card(cid)
		if not c.is_empty():
			deck.append(c.duplicate(true))
	return deck

# ------------------------------------------------------------------ #
#  Internal card factory
# ------------------------------------------------------------------ #
func _card(id: String, name: String, desc: String, type: String, cost: int,
		eff: Dictionary, fx: Dictionary, proto: Dictionary,
		tip: String, trap: bool = false) -> void:
	all_cards[id] = {
		"id": id, "name": name, "description": desc,
		"type": type, "energy_cost": cost,
		"effectiveness": eff,   # {threat_type: damage}
		"effects": fx,          # {damage, shield, draw, heal}
		"proto_comment": proto, # {effective, neutral, trap}
		"tooltip": tip,
		"is_trap": trap
	}

# ================================================================== #
#  LEVEL 1 — SMISHING
# ================================================================== #
func _load_smishing_cards() -> void:
	_card("report_sms", "Report SMS", "Forward the suspicious text to your carrier's spam line.",
		TYPE_COUNTER, 1,
		{T_SMISHING:20, T_PHISHING:5, "default":3},
		{"damage":20,"shield":0,"draw":0,"heal":0},
		{"effective":"Excellent! On most carriers forward spam to 7726 (SPAM). This helps block the scammer for EVERYONE.",
		 "neutral":"Reporting always helps, but there may be a stronger card for this threat.",
		 "trap":""},
		"Forward suspicious texts to 7726 (SPAM). On iPhone: tap the number → Report Junk. This blocks the number network-wide.")

	_card("verify_sender_sms", "Verify Sender", "Call the bank directly using the number on the BACK of your card.",
		TYPE_DETECTION, 1,
		{T_SMISHING:18, T_SOCIAL:12, "default":5},
		{"damage":18,"shield":0,"draw":1,"heal":0},
		{"effective":"Smart! Never use phone numbers provided INSIDE a suspicious message — always find the official number independently.",
		 "neutral":"Verification is always wise, though another card is more effective here.",
		 "trap":""},
		"Key rule: always verify by calling the number printed on your card or found on the official website — never from the suspicious message itself.")

	_card("block_number", "Block Number", "Block the suspicious number to stop further messages.",
		TYPE_PREVENTION, 1,
		{T_SMISHING:15, "default":2},
		{"damage":15,"shield":8,"draw":0,"heal":0},
		{"effective":"Good move! Blocking prevents future harassment from this number. Combine with reporting for maximum effect.",
		 "neutral":"Blocking helps stop repeat contact, but doesn't fully address this threat type.",
		 "trap":""},
		"iPhone: Settings → Messages → Filter Unknown Senders. Android: Open the message → More → Block number.")

	_card("dont_click_links", "Don't Click Links", "Recognise and avoid clicking any links in unexpected texts.",
		TYPE_PREVENTION, 1,
		{T_SMISHING:17, T_PHISHING:17, "default":8},
		{"damage":17,"shield":10,"draw":0,"heal":0},
		{"effective":"Perfect! Legitimate organisations NEVER ask for sensitive info via text links. When in doubt — DON'T click!",
		 "neutral":"Not clicking suspicious links is always a great habit regardless of attack type!",
		 "trap":""},
		"If a text has a link asking for personal/financial info it is almost certainly a scam. Navigate to the official site manually instead.")

	_card("enable_2fa_basic", "Enable Two-Factor Auth", "Protect accounts with a second verification step.",
		TYPE_PREVENTION, 2,
		{T_SMISHING:12, T_PHISHING:12, T_BRUTE:18, T_MITM:10, "default":8},
		{"damage":12,"shield":15,"draw":0,"heal":0},
		{"effective":"2FA means even a stolen password is useless — attackers also need your physical device. Enable it on EVERY important account!",
		 "neutral":"2FA is valuable protection in almost every attack scenario!",
		 "trap":""},
		"2FA types ranked by security: Authenticator app (best) > Hardware key > SMS code. Use an app like Authy or Google Authenticator.")

	_card("spam_filter", "Enable Spam Filter", "Turn on your phone's built-in spam/junk message protection.",
		TYPE_PREVENTION, 1,
		{T_SMISHING:14, T_PHISHING:10, "default":5},
		{"damage":14,"shield":6,"draw":0,"heal":0},
		{"effective":"Modern phones have powerful AI-powered spam filters. Enable 'Filter Unknown Senders' right now in your message settings!",
		 "neutral":"Spam filters are helpful across many communication-based attacks.",
		 "trap":""},
		"iPhone: Settings → Messages → Filter Unknown Senders. Android: Messages app → Settings → Spam Protection → Enable.")

	_card("contact_bank_directly", "Contact Bank Directly", "Call your bank's official number to verify any alerts.",
		TYPE_COUNTER, 2,
		{T_SMISHING:22, T_PHISHING:20, T_SOCIAL:18, "default":8},
		{"damage":22,"shield":0,"draw":0,"heal":5},
		{"effective":"Excellent! Calling through official channels immediately exposes the scam AND protects your account. This one habit stops most financial fraud.",
		 "neutral":"Contacting official channels is almost always the right instinct!",
		 "trap":""},
		"The number on the BACK of your debit/credit card is always legitimate. Use it whenever you get an unexpected alert about your account.")

	# --- Trap cards ---
	_card("click_link", "Click the Link", "Click the link in the suspicious text to 'verify' your account...",
		TYPE_TRAP, 0,
		{T_SMISHING:-15, T_PHISHING:-15, "default":-10},
		{"damage":-15,"shield":-5,"draw":0,"heal":-10},
		{"effective":"","neutral":"",
		 "trap":"OH NO! You clicked a malicious link! This may install malware or lead to a fake login page. NEVER click links in unexpected messages!"},
		"⚠️ WARNING: Clicking links in suspicious texts is exactly what attackers want. It leads to fake websites or malware downloads.")

	_card("reply_with_info", "Reply with Info", "Reply to the text with your account details to 'verify'...",
		TYPE_TRAP, 0,
		{T_SMISHING:-20, "default":-15},
		{"damage":-20,"shield":0,"draw":0,"heal":-15},
		{"effective":"","neutral":"",
		 "trap":"You handed the attacker everything they need! Legitimate organisations NEVER ask for sensitive info via text message. Never!"},
		"⚠️ CRITICAL: No real bank, government agency, or company will ever ask for your password or full account number via SMS.")

# ================================================================== #
#  LEVEL 2 — PHISHING
# ================================================================== #
func _load_phishing_cards() -> void:
	_card("check_url", "Check the URL", "Carefully examine the web address before clicking.",
		TYPE_DETECTION, 1,
		{T_PHISHING:20, T_SMISHING:10, T_MITM:8, "default":5},
		{"damage":20,"shield":0,"draw":1,"heal":0},
		{"effective":"Sharp eyes! Phishers use tricks like 'paypa1.com' (number 1, not letter l) or 'secure-paypal-login.xyz'. The domain is the truth!",
		 "neutral":"Checking URLs is one of the best security habits you can build, whatever the threat.",
		 "trap":""},
		"Check: 1) Is it HTTPS? 2) Is the domain spelled correctly? 3) Does the domain match who you expect? Hover over links to preview the URL before clicking.")

	_card("hover_before_click", "Hover Before Clicking", "Hover your mouse to preview where a link actually goes.",
		TYPE_DETECTION, 1,
		{T_PHISHING:16, T_SMISHING:12, "default":6},
		{"damage":16,"shield":0,"draw":1,"heal":0},
		{"effective":"Pro tip! The visible link text can say ANYTHING. Hovering reveals the real destination in your browser status bar. Always check before you click!",
		 "neutral":"Hovering over links is always a useful habit.",
		 "trap":""},
		"On desktop: hover a link and look at the bottom-left of your browser for the real URL. On mobile, press and hold to preview.")

	_card("report_phishing", "Report Phishing Email", "Report the email to your provider and IT security team.",
		TYPE_COUNTER, 1,
		{T_PHISHING:22, T_SMISHING:8, "default":5},
		{"damage":22,"shield":0,"draw":0,"heal":3},
		{"effective":"Perfect response! In Gmail: three-dot menu → Report Phishing. In Outlook: Report Message button. Also forward to phishing@apwg.org.",
		 "neutral":"Reporting is always a positive action — it protects others too.",
		 "trap":""},
		"Every report helps train spam filters and can lead to the attacker's infrastructure being taken down. It protects not just you but everyone.")

	_card("email_filter", "Email Filter Setup", "Configure advanced spam and phishing filters on your email.",
		TYPE_PREVENTION, 2,
		{T_PHISHING:15, T_SMISHING:8, "default":8},
		{"damage":15,"shield":12,"draw":0,"heal":0},
		{"effective":"Smart setup! Email filters catch the vast majority of phishing automatically. Marking phishing that gets through trains the filter to be even better.",
		 "neutral":"Email filters are great preventive measures across communication attacks.",
		 "trap":""},
		"Gmail/Outlook both have strong built-in phishing detection. For corporate email, ask IT to enable Advanced Threat Protection (ATP).")

	_card("verify_sender_email", "Verify Email Sender", "Expand the email to check the REAL address, not just the display name.",
		TYPE_DETECTION, 1,
		{T_PHISHING:18, T_SOCIAL:12, "default":5},
		{"damage":18,"shield":0,"draw":1,"heal":0},
		{"effective":"Critical skill! 'PayPal Support' is just a display name — the actual address could be 'hax0r99@evil.ru'. Always click to expand and see the real address!",
		 "neutral":"Verifying senders is smart practice across many attack scenarios.",
		 "trap":""},
		"In Gmail: click the sender name to expand the full email address. In Outlook: hover over the name. The domain after @ is what matters.")

	_card("dont_enter_credentials", "Don't Enter Credentials", "Refuse to type passwords on any page you reached via a link.",
		TYPE_PREVENTION, 1,
		{T_PHISHING:19, T_SMISHING:15, T_SOCIAL:15, "default":10},
		{"damage":19,"shield":12,"draw":0,"heal":0},
		{"effective":"Golden rule! Credential harvesting is the #1 goal of phishing. If you arrived via a link in an email — navigate to the official site yourself instead.",
		 "neutral":"Protecting credentials is critical in almost every attack type.",
		 "trap":""},
		"Safe practice: if you get an email about your account, open a NEW browser tab and type the website address yourself. Don't follow the email's link.")

	_card("use_password_manager", "Use Password Manager", "A password manager auto-fills ONLY on the real site — never on fakes.",
		TYPE_PREVENTION, 2,
		{T_PHISHING:14, T_BRUTE:12, T_MITM:8, "default":8},
		{"damage":14,"shield":15,"draw":0,"heal":0},
		{"effective":"Password managers are inherently phishing-resistant! They recognise URLs. If you're on a fake site the manager won't fill — silently warning you!",
		 "neutral":"Password managers provide layered protection across many attack types.",
		 "trap":""},
		"Free options: Bitwarden, KeePass. Paid: 1Password, Dashlane. They generate strong unique passwords AND refuse to fill on fake sites.")

	# --- Trap cards ---
	_card("click_suspicious_link", "Click Suspicious Link", "Click the link in the phishing email to 'check your account'...",
		TYPE_TRAP, 0,
		{T_PHISHING:-18, "default":-12},
		{"damage":-18,"shield":0,"draw":0,"heal":-10},
		{"effective":"","neutral":"",
		 "trap":"You navigated to a convincing fake website! The attacker is now trying to harvest your credentials. Always verify URLs before clicking!"},
		"⚠️ Phishing links lead to pixel-perfect fake login pages. The only way to stay safe is to check the URL or navigate there yourself.")

	_card("enter_password_phishing", "Enter Your Password", "Type your credentials into the suspicious login page...",
		TYPE_TRAP, 0,
		{T_PHISHING:-25, "default":-20},
		{"damage":-25,"shield":0,"draw":0,"heal":-15},
		{"effective":"","neutral":"",
		 "trap":"Your credentials were stolen the instant you typed them! Change your password on the REAL site immediately and enable 2FA right now!"},
		"⚠️ CRITICAL: Once you submit credentials on a phishing site the attacker has them instantly. Change passwords and enable 2FA on the real site immediately.")

# ================================================================== #
#  LEVEL 3 — BRUTE FORCE
# ================================================================== #
func _load_brute_force_cards() -> void:
	_card("strong_password", "Strong Password Policy", "Use a long, complex password with mixed character types.",
		TYPE_COUNTER, 1,
		{T_BRUTE:22, T_PHISHING:8, T_MITM:8, "default":8},
		{"damage":22,"shield":8,"draw":0,"heal":0},
		{"effective":"Brilliant! A 14-char password with symbols takes centuries to crack. Try a passphrase: 'Coffee!Laptop?Sunrise3' — strong AND memorable!",
		 "neutral":"Strong passwords are valuable protection across many attack types.",
		 "trap":""},
		"Password strength: 8 chars = hours. 12 mixed = years. 16 mixed = longer than the universe. Use a passphrase or password manager to generate them.")

	_card("account_lockout", "Account Lockout Policy", "Lock the account after a number of failed login attempts.",
		TYPE_COUNTER, 1,
		{T_BRUTE:20, "default":5},
		{"damage":20,"shield":0,"draw":0,"heal":0},
		{"effective":"Perfect counter! If accounts lock after 5 failed attempts, brute force becomes practically impossible. Enable login alerts too!",
		 "neutral":"Account lockout is a targeted brute-force defense.",
		 "trap":""},
		"Most services let you see login history and set up alerts. Check: Gmail Security, Facebook Security, your bank's security settings.")

	_card("mfa_advanced", "Multi-Factor Authentication", "Require a second factor beyond just the password.",
		TYPE_PREVENTION, 2,
		{T_BRUTE:25, T_PHISHING:15, T_SMISHING:10, T_MITM:12, "default":10},
		{"damage":25,"shield":15,"draw":0,"heal":0},
		{"effective":"MFA is the SINGLE MOST EFFECTIVE defense against brute force! Even a cracked password is useless — the attacker still needs your physical device.",
		 "neutral":"MFA provides strong protection across many attack scenarios.",
		 "trap":""},
		"Best MFA apps: Authy, Google Authenticator, Microsoft Authenticator. Avoid SMS-based 2FA if possible — it can be bypassed via SIM-swapping.")

	_card("rate_limiting", "Rate Limiting", "Limit login attempts to a small number per minute per IP.",
		TYPE_COUNTER, 1,
		{T_BRUTE:18, T_DDOS:15, "default":5},
		{"damage":18,"shield":5,"draw":0,"heal":0},
		{"effective":"Excellent! Rate limiting turns a '1-hour crack' into a '1-million-year crack'. Waiting 1 second between attempts stops automated tools cold.",
		 "neutral":"Rate limiting slows down automated attacks of many kinds.",
		 "trap":""},
		"Rate limiting + account lockout = brute force is effectively impossible. Most web frameworks have built-in support. Cloudflare offers this for free.")

	_card("captcha", "CAPTCHA Protection", "Require human verification to prevent automated login attempts.",
		TYPE_PREVENTION, 1,
		{T_BRUTE:15, T_DDOS:12, "default":5},
		{"damage":15,"shield":8,"draw":0,"heal":0},
		{"effective":"CAPTCHAs stop automated bots cold! While not perfect, even simple ones slow attackers dramatically. Modern invisible CAPTCHAs detect human behaviour.",
		 "neutral":"CAPTCHAs are designed specifically to stop automated attacks.",
		 "trap":""},
		"CAPTCHA = Completely Automated Public Turing test to tell Computers and Humans Apart. Google reCAPTCHA v3 works invisibly by analysing behaviour patterns.")

	_card("password_manager_l3", "Password Manager", "Generate and store unique, complex passwords for every account.",
		TYPE_PREVENTION, 2,
		{T_BRUTE:15, T_PHISHING:14, "default":10},
		{"damage":15,"shield":12,"draw":0,"heal":0},
		{"effective":"Password managers generate impossible-to-crack random passwords like 'k#9Xm!2nQz4@Lp7R' — brute force takes billions of years against those!",
		 "neutral":"Password managers are excellent across almost every security scenario.",
		 "trap":""},
		"Free: Bitwarden (highly recommended), KeePass (offline). Paid: 1Password. You only remember ONE master password — the manager handles the rest.")

	_card("monitor_logins", "Monitor Login Attempts", "Review your account activity log for suspicious login attempts.",
		TYPE_DETECTION, 1,
		{T_BRUTE:15, T_MITM:10, "default":8},
		{"damage":15,"shield":0,"draw":2,"heal":0},
		{"effective":"Vigilance pays off! Unexpected logins from unknown locations or devices are red flags. Most services let you end those sessions immediately.",
		 "neutral":"Monitoring account activity is good practice in every security scenario.",
		 "trap":""},
		"Check login history: Gmail → Security → Your devices. Facebook → Settings → Security. Look for unknown locations or devices — log them out instantly.")

	# --- Trap cards ---
	_card("simple_password", "Use Simple Password", "Use an easy-to-remember password like 'password123'...",
		TYPE_TRAP, 0,
		{T_BRUTE:-20, "default":-10},
		{"damage":-20,"shield":0,"draw":0,"heal":-10},
		{"effective":"","neutral":"",
		 "trap":"The bot cracked 'password123' in 0.002 seconds! The top 20 most common passwords are cracked INSTANTLY. Use complex, unique passwords!"},
		"⚠️ 'password', '123456', 'qwerty' are always in brute-force dictionaries. Using them is like locking your door but leaving the key in the lock.")

	_card("same_password", "Same Password Everywhere", "Reuse the same password across all your accounts...",
		TYPE_TRAP, 0,
		{T_BRUTE:-15, "default":-12},
		{"damage":-15,"shield":-10,"draw":0,"heal":-8},
		{"effective":"","neutral":"",
		 "trap":"Credential stuffing! One breach compromises ALL your accounts. Attackers buy lists of leaked passwords and try them everywhere automatically!"},
		"⚠️ If one site is breached and you reuse passwords, attackers use automated tools to try that password on hundreds of other services within hours.")

# ================================================================== #
#  LEVEL 4 — SOCIAL ENGINEERING
# ================================================================== #
func _load_social_cards() -> void:
	_card("verify_identity", "Verify Identity", "Ask for employee ID, name, and department — then call back through official channels.",
		TYPE_COUNTER, 1,
		{T_SOCIAL:22, T_PHISHING:12, T_SMISHING:8, "default":8},
		{"damage":22,"shield":0,"draw":0,"heal":0},
		{"effective":"Perfect defence! Ask for their employee ID and department, hang up, find the official number independently, and call back to verify. Legitimate staff won't mind!",
		 "neutral":"Identity verification is great practice in many situations.",
		 "trap":""},
		"The callback rule: 1) Note their name/department 2) Hang up politely 3) Find the OFFICIAL company number independently 4) Call and verify the original request.")

	_card("never_share_password", "Never Share Password", "Refuse to give your password to ANYONE — including 'IT Support'.",
		TYPE_PREVENTION, 1,
		{T_SOCIAL:24, T_PHISHING:12, "default":10},
		{"damage":24,"shield":10,"draw":0,"heal":0},
		{"effective":"Golden rule of security! Real IT staff have admin tools and NEVER need your personal password. Any IT person asking for it is either untrained or malicious.",
		 "neutral":"Password protection is critical across every attack type.",
		 "trap":""},
		"Company IT departments have admin access that bypasses personal passwords entirely. A request for your password is ALWAYS a red flag — full stop.")

	_card("official_callback", "Official Callback", "Hang up and call back using the number on the official website.",
		TYPE_COUNTER, 2,
		{T_SOCIAL:20, T_SMISHING:15, T_PHISHING:10, "default":8},
		{"damage":20,"shield":0,"draw":0,"heal":5},
		{"effective":"Textbook defence! Hanging up removes the attacker's control. Calling through official channels confirms legitimacy. This one technique stops the vast majority of phone scams.",
		 "neutral":"Calling through official channels is a reliable verification method in many scenarios.",
		 "trap":""},
		"Any legitimate caller will understand and appreciate you calling back through official channels. If they resist or create more urgency — that itself proves it's a scam.")

	_card("security_awareness", "Security Awareness", "Apply knowledge of manipulation tactics to recognise the attack.",
		TYPE_DETECTION, 1,
		{T_SOCIAL:18, T_PHISHING:15, T_SMISHING:12, "default":10},
		{"damage":18,"shield":0,"draw":2,"heal":0},
		{"effective":"Knowledge is the ultimate weapon! Social engineers use: Urgency, Authority, Fear, Scarcity, Reciprocity. Recognising these psychological triggers neutralises them.",
		 "neutral":"Security awareness is valuable against almost every type of attack.",
		 "trap":""},
		"SCAM red flags: Urgency ('Act NOW!'), Authority ('I'm from the IRS'), Fear ('Your computer is infected'), Unusual payment methods (gift cards, crypto). Slow down and think.")

	_card("report_suspicious_call", "Report Suspicious Call", "Report the incident to your organisation and national authorities.",
		TYPE_COUNTER, 1,
		{T_SOCIAL:16, "default":6},
		{"damage":16,"shield":0,"draw":0,"heal":3},
		{"effective":"Excellent! Reporting helps catch criminals. Report to: your company's security team, your national cybercrime agency, and the platform/service being impersonated.",
		 "neutral":"Reporting is always a positive action in security incidents.",
		 "trap":""},
		"US: FTC at reportfraud.ftc.gov. UK: Action Fraud at 0300 123 2040. Australia: ReportCyber. Your report can prevent the same attack on others.")

	_card("least_privilege", "Principle of Least Privilege", "Only grant access to what's absolutely needed — nothing more.",
		TYPE_PREVENTION, 2,
		{T_SOCIAL:16, T_SQLI:14, "default":8},
		{"damage":16,"shield":12,"draw":0,"heal":0},
		{"effective":"Smart architecture! Least privilege limits blast radius. Even if an attacker tricks one employee, they only get access to that person's limited permissions.",
		 "neutral":"Least privilege is a fundamental security principle that applies broadly.",
		 "trap":""},
		"In practice: don't give admin rights to regular users. On shared computers, use standard accounts daily. Only use admin when genuinely needed.")

	# --- Trap cards ---
	_card("share_password_it", "Share Password with 'IT'", "Give your password to the caller claiming to be IT Support...",
		TYPE_TRAP, 0,
		{T_SOCIAL:-25, "default":-18},
		{"damage":-25,"shield":0,"draw":0,"heal":-15},
		{"effective":"","neutral":"",
		 "trap":"Major breach! Real IT staff NEVER need your password. You handed an attacker full account access. Change ALL passwords immediately!"},
		"⚠️ CRITICAL: This is the most common social engineering trap. IT departments have administrative tools that bypass your personal password entirely.")

	_card("comply_under_pressure", "Comply Under Pressure", "The caller is very insistent and urgent, so you comply...",
		TYPE_TRAP, 0,
		{T_SOCIAL:-18, "default":-12},
		{"damage":-18,"shield":0,"draw":0,"heal":-8},
		{"effective":"","neutral":"",
		 "trap":"Pressure tactics are the attacker's primary tool! Urgency and authority are manufactured to override your rational thinking. Slow down — take your time."},
		"⚠️ Urgency is a manipulation technique. Legitimate requests can ALWAYS wait for proper verification. The pressure itself is the warning sign.")

# ================================================================== #
#  LEVEL 5 — RANSOMWARE
# ================================================================== #
func _load_ransomware_cards() -> void:
	_card("restore_from_backup", "Restore from Backup", "Recover all files from a clean, offline backup.",
		TYPE_COUNTER, 2,
		{T_RANSOM:28, "default":5},
		{"damage":28,"shield":0,"draw":0,"heal":15},
		{"effective":"The ULTIMATE ransomware defence! With clean backups, ransomware has ZERO power over you. This is why the 3-2-1 backup rule is non-negotiable.",
		 "neutral":"Backups are foundational to any data recovery strategy.",
		 "trap":""},
		"3-2-1 Backup Rule: 3 copies, on 2 different media types, with 1 off-site/cloud copy. Windows Backup, Mac Time Machine, plus Google Drive or OneDrive for cloud.")

	_card("disconnect_network", "Disconnect from Network", "Immediately unplug network cables and disable WiFi to contain the spread.",
		TYPE_PREVENTION, 1,
		{T_RANSOM:20, T_DDOS:8, "default":8},
		{"damage":20,"shield":15,"draw":0,"heal":0},
		{"effective":"Crucial first response! Ransomware tries to spread across your network to other devices. Disconnecting NOW contains the damage. Do this FIRST before anything else!",
		 "neutral":"Network isolation is key containment for many attack types.",
		 "trap":""},
		"Ransomware response order: 1) Disconnect from network (unplug ethernet, disable WiFi) 2) Alert IT/security team 3) Preserve evidence 4) Restore from backup.")

	_card("run_antivirus", "Run Antivirus Scan", "Use antivirus software to detect and quarantine the ransomware.",
		TYPE_COUNTER, 1,
		{T_RANSOM:18, "default":8},
		{"damage":18,"shield":0,"draw":0,"heal":5},
		{"effective":"Antivirus can detect and remove many ransomware strains! Windows Defender (free, built-in) is highly effective. Run a full scan from Safe Mode for best results.",
		 "neutral":"Antivirus scanning helps detect many types of malicious software.",
		 "trap":""},
		"Boot into Safe Mode (F8 during startup) then run your antivirus. Malwarebytes (free version) is excellent for malware removal. Also change all passwords after cleaning.")

	_card("security_patches", "Apply Security Patches", "Keep OS and software up-to-date with the latest security fixes.",
		TYPE_PREVENTION, 2,
		{T_RANSOM:15, T_SQLI:12, T_MITM:10, "default":10},
		{"damage":15,"shield":12,"draw":0,"heal":0},
		{"effective":"Critical prevention! The WannaCry ransomware (200,000 victims) exploited a Windows flaw patched 2 months BEFORE the attack. Unpatched systems are sitting ducks.",
		 "neutral":"Patching is fundamental security hygiene against many vulnerability-based attacks.",
		 "trap":""},
		"Enable automatic updates: Windows: Settings → Update & Security → Windows Update. Mac: System Preferences → Software Update. Do the same for all applications.")

	_card("dont_pay_ransom", "Don't Pay Ransom", "Refuse to pay the demanded ransom.",
		TYPE_COUNTER, 1,
		{T_RANSOM:18, "default":5},
		{"damage":18,"shield":0,"draw":1,"heal":0},
		{"effective":"Right call! The FBI and cybersecurity experts advise against paying. 1) It funds criminals 2) Marks you as a willing payer 3) Often doesn't even restore files!",
		 "neutral":"Standing firm against extortion is always the right principle.",
		 "trap":""},
		"Only about 65% of victims who pay actually get their files back. Payment guarantees nothing, funds future attacks, and may make you a target for repeat ransomware.")

	_card("incident_response_plan", "Incident Response Plan", "Execute your pre-planned security incident response procedure.",
		TYPE_RECOVERY, 2,
		{T_RANSOM:12, T_DDOS:15, T_SQLI:10, "default":10},
		{"damage":12,"shield":0,"draw":1,"heal":15},
		{"effective":"Preparedness is everything! Organisations with tested IR plans recover 50% faster. Knowing exactly what to do in advance prevents costly panic-driven mistakes.",
		 "neutral":"Having a response plan is invaluable when facing any type of security incident.",
		 "trap":""},
		"A basic IR plan: 1) Detect & identify 2) Contain 3) Eradicate 4) Recover 5) Post-incident review. Writing it BEFORE an attack saves critical time when every minute counts.")

	# --- Trap cards ---
	_card("pay_ransom", "Pay the Ransom", "Send the demanded Bitcoin payment to get decryption keys...",
		TYPE_TRAP, 0,
		{T_RANSOM:-20, "default":-15},
		{"damage":-20,"shield":0,"draw":0,"heal":-20},
		{"effective":"","neutral":"",
		 "trap":"You paid — and they didn't send the key! Paying funds criminal organisations, marks you as a reliable payer, and often doesn't even work. Never pay ransoms!"},
		"⚠️ The FBI advises against paying ransoms. Only ~65% of payers recover files. Payment guarantees nothing except funding the next wave of attacks.")

	_card("restart_infected_pc", "Restart the Computer", "Restart the infected machine hoping it fixes the problem...",
		TYPE_TRAP, 0,
		{T_RANSOM:-12, "default":-8},
		{"damage":-12,"shield":0,"draw":0,"heal":-5},
		{"effective":"","neutral":"",
		 "trap":"Restarting can actually trigger MORE encryption! Some ransomware is designed to encrypt more files on reboot. Disconnect from the network FIRST, then call IT."},
		"⚠️ With ransomware active, restarting can worsen the situation. The correct first step is always to disconnect from the network to prevent spread.")

# ================================================================== #
#  LEVEL 6 — SQL INJECTION
# ================================================================== #
func _load_sqli_cards() -> void:
	_card("input_validation", "Input Validation", "Validate and sanitise all user input before processing.",
		TYPE_COUNTER, 1,
		{T_SQLI:22, "default":8},
		{"damage":22,"shield":0,"draw":0,"heal":0},
		{"effective":"Fundamental principle! A name field should only accept letters — not SQL commands. Rejecting unexpected characters blocks most injection attempts at the door.",
		 "neutral":"Input validation is a core web security principle applicable broadly.",
		 "trap":""},
		"Whitelist what's allowed (letters/numbers for a name field) rather than blacklisting what's not. Blacklists can always be bypassed — whitelists cannot.")

	_card("prepared_statements", "Prepared Statements", "Use parameterised queries to separate SQL code from user data.",
		TYPE_COUNTER, 2,
		{T_SQLI:28, "default":5},
		{"damage":28,"shield":5,"draw":0,"heal":0},
		{"effective":"The gold standard! Prepared statements tell the database: 'this is data, NOT code'. User input can never become executable SQL. Injection becomes structurally impossible.",
		 "neutral":"Parameterised queries are a technical fix specifically for database security.",
		 "trap":""},
		"Example: Instead of query = 'SELECT * FROM users WHERE id = ' + userInput, use: query = 'SELECT * FROM users WHERE id = ?' with userInput as a parameter.")

	_card("waf", "Web Application Firewall", "Deploy a WAF to filter malicious web requests.",
		TYPE_PREVENTION, 2,
		{T_SQLI:18, T_DDOS:15, T_MITM:8, "default":10},
		{"damage":18,"shield":12,"draw":0,"heal":0},
		{"effective":"Great defensive layer! A WAF analyses traffic and blocks requests containing SQL injection patterns, XSS, and other attacks. Cloudflare offers a free tier!",
		 "neutral":"WAFs provide defence-in-depth against various web application attacks.",
		 "trap":""},
		"WAF providers: Cloudflare (free tier available), AWS WAF, Azure WAF, Sucuri. A WAF is not a substitute for secure coding but adds an important layer of protection.")

	_card("least_privilege_db", "Least Privilege DB Access", "Database accounts should only have minimum necessary permissions.",
		TYPE_PREVENTION, 1,
		{T_SQLI:16, T_SOCIAL:10, "default":8},
		{"damage":16,"shield":10,"draw":0,"heal":0},
		{"effective":"Smart architecture! If the web app only needs to READ data, why should it have DELETE permission? Least privilege limits damage even when injection succeeds.",
		 "neutral":"Least privilege is a fundamental security principle applicable everywhere.",
		 "trap":""},
		"A web app's DB user should only have SELECT, INSERT, UPDATE — never DROP TABLE or ALTER. This way even a successful SQL injection has limited blast radius.")

	_card("error_handling", "Safe Error Handling", "Never expose database errors or stack traces to end users.",
		TYPE_DETECTION, 1,
		{T_SQLI:14, "default":6},
		{"damage":14,"shield":0,"draw":1,"heal":0},
		{"effective":"Important! Verbose SQL errors tell attackers exactly what backend you're using and how your database is structured — a roadmap for their attack. Show generic errors only.",
		 "neutral":"Proper error handling is good security hygiene across application types.",
		 "trap":""},
		"Never show raw SQL errors to users. Log errors server-side for developers but show users only generic messages like 'An error occurred. Please try again.'")

	_card("security_testing", "Regular Security Testing", "Conduct penetration testing and code reviews for vulnerabilities.",
		TYPE_DETECTION, 2,
		{T_SQLI:14, T_MITM:10, "default":10},
		{"damage":14,"shield":0,"draw":2,"heal":0},
		{"effective":"Proactive defence! Finding your own vulnerabilities before attackers do is far cheaper than recovering from a breach. Tools like OWASP ZAP can scan automatically.",
		 "neutral":"Security testing is valuable across all application security domains.",
		 "trap":""},
		"Free tools: OWASP ZAP (web app scanner), Burp Suite Community, SQLmap (SQL injection tester). For production apps, consider professional penetration testing annually.")

# ================================================================== #
#  LEVEL 7 — MAN IN THE MIDDLE
# ================================================================== #
func _load_mitm_cards() -> void:
	_card("use_https", "Use HTTPS Only", "Only enter sensitive information on HTTPS-encrypted websites.",
		TYPE_PREVENTION, 1,
		{T_MITM:20, T_PHISHING:10, "default":8},
		{"damage":20,"shield":10,"draw":0,"heal":0},
		{"effective":"Essential! HTTPS encrypts your connection. Even if someone intercepts it, they see only random-looking encrypted data — completely unreadable gibberish.",
		 "neutral":"HTTPS is fundamental web security applicable in many scenarios.",
		 "trap":""},
		"Look for the padlock icon in your browser's address bar. Browsers now show 'Not Secure' warnings on HTTP sites. ALWAYS heed these warnings on any sensitive page.")

	_card("use_vpn", "Use a VPN", "Route all traffic through an encrypted VPN tunnel.",
		TYPE_PREVENTION, 2,
		{T_MITM:18, T_DDOS:10, "default":10},
		{"damage":18,"shield":12,"draw":0,"heal":0},
		{"effective":"Excellent! A VPN encrypts ALL your traffic — even on public WiFi, interceptors see only encrypted data. Critical when using café, hotel, or airport networks.",
		 "neutral":"VPNs provide privacy and security benefits across many scenarios.",
		 "trap":""},
		"Trustworthy VPNs: ProtonVPN (free tier, Switzerland-based), Mullvad, NordVPN. Avoid free VPNs — many sell your browsing data, defeating the purpose entirely.")

	_card("certificate_validation", "Certificate Validation", "Check SSL/TLS certificate validity before trusting a website.",
		TYPE_DETECTION, 1,
		{T_MITM:18, T_PHISHING:15, "default":8},
		{"damage":18,"shield":0,"draw":1,"heal":0},
		{"effective":"Sharp! SSL certificates prove a website's identity. A certificate warning means something is VERY wrong. Your browser is literally screaming 'DANGER — don't proceed!'",
		 "neutral":"Certificate checking is key for web security and site authenticity.",
		 "trap":""},
		"Certificate warning = red padlock / 'Not Secure' / 'Your connection is not private'. STOP immediately. Do NOT click 'Proceed anyway' on any page involving sensitive data.")

	_card("end_to_end_encryption", "End-to-End Encryption", "Use E2E-encrypted messaging to prevent eavesdropping.",
		TYPE_PREVENTION, 2,
		{T_MITM:22, T_SOCIAL:8, "default":10},
		{"damage":22,"shield":12,"draw":0,"heal":0},
		{"effective":"Gold standard for messaging! E2E means only you and the recipient can decrypt messages — not even the service provider. Even if intercepted it's completely unreadable.",
		 "neutral":"End-to-end encryption protects communications in many threat scenarios.",
		 "trap":""},
		"Apps with real E2E encryption: Signal (best — open source, non-profit), WhatsApp (E2E but owned by Meta), iMessage (Apple-to-Apple only). Regular SMS has NO encryption.")

	_card("avoid_public_wifi", "Avoid Public WiFi", "Use mobile data for sensitive tasks instead of public WiFi.",
		TYPE_PREVENTION, 1,
		{T_MITM:16, "default":8},
		{"damage":16,"shield":10,"draw":0,"heal":0},
		{"effective":"Wise choice! Public WiFi is an attacker's playground. For banking, email, or anything sensitive — use your mobile data. It's encrypted by the carrier and far harder to intercept.",
		 "neutral":"Avoiding untrusted networks is smart precaution in security contexts.",
		 "trap":""},
		"If you MUST use public WiFi: use a VPN, avoid banking/passwords, use HTTPS sites only, and forget the network immediately after so your device doesn't auto-connect.")

	_card("secure_dns", "Use Secure DNS", "Configure DNS-over-HTTPS to prevent DNS hijacking attacks.",
		TYPE_PREVENTION, 1,
		{T_MITM:14, "default":6},
		{"damage":14,"shield":8,"draw":0,"heal":0},
		{"effective":"Technical but powerful! DNS-over-HTTPS encrypts your DNS queries so attackers can't redirect you to fake sites even on compromised networks.",
		 "neutral":"Secure DNS provides an additional layer of privacy and integrity.",
		 "trap":""},
		"Enable DNS-over-HTTPS: Chrome/Firefox: Settings → Privacy → Secure DNS → Cloudflare (1.1.1.1) or Google (8.8.8.8). This encrypts your domain lookups.")

	# --- Trap cards ---
	_card("ignore_cert_warning", "Ignore Certificate Warning", "Click 'Proceed Anyway' on the scary security warning...",
		TYPE_TRAP, 0,
		{T_MITM:-20, "default":-12},
		{"damage":-20,"shield":0,"draw":0,"heal":-12},
		{"effective":"","neutral":"",
		 "trap":"You ignored your browser screaming at you! Your connection is now intercepted. Certificate warnings exist for ONE reason — to stop you from doing exactly this!"},
		"⚠️ Browser certificate warnings are NOT false alarms to click through. They mean something is genuinely wrong with the site's security. ALWAYS stop and investigate.")

	_card("use_public_wifi_no_vpn", "Use Public WiFi (No VPN)", "Connect to the free café WiFi for banking and email...",
		TYPE_TRAP, 0,
		{T_MITM:-15, "default":-10},
		{"damage":-15,"shield":0,"draw":0,"heal":-8},
		{"effective":"","neutral":"",
		 "trap":"An attacker on the same network is reading your unencrypted traffic! Public WiFi + no VPN + sensitive data = identity theft waiting to happen."},
		"⚠️ Public WiFi attacks are simple and common. Evil Twin hotspots (fake access points) and packet sniffing require only basic, cheap equipment to execute.")

# ================================================================== #
#  LEVEL 8 — DDoS
# ================================================================== #
func _load_ddos_cards() -> void:
	_card("rate_limiting_ddos", "Rate Limiting Rules", "Enforce strict request rate limits per IP address.",
		TYPE_COUNTER, 1,
		{T_DDOS:20, T_BRUTE:15, "default":8},
		{"damage":20,"shield":8,"draw":0,"heal":0},
		{"effective":"Precise and effective! One IP cannot legitimately make 10,000 requests/second. Rate limiting identifies and blocks this abnormal behaviour automatically.",
		 "neutral":"Rate limiting helps against various volumetric and automated attacks.",
		 "trap":""},
		"Most web frameworks support rate limiting middleware. Nginx/Apache have built-in modules. Cloudflare's free tier includes powerful rate limiting and DDoS mitigation.")

	_card("cdn_protection", "CDN DDoS Protection", "Route traffic through a CDN with massive DDoS mitigation capacity.",
		TYPE_PREVENTION, 2,
		{T_DDOS:22, "default":8},
		{"damage":22,"shield":15,"draw":0,"heal":0},
		{"effective":"Powerful architecture! CDNs like Cloudflare absorb attack traffic across their global network of hundreds of data centres. Your server stays protected behind their shield.",
		 "neutral":"CDNs improve both performance and security for any web service.",
		 "trap":""},
		"Cloudflare offers free DDoS protection for websites. AWS CloudFront, Akamai, and Fastly are enterprise options. A CDN is the single most impactful DDoS defence available.")

	_card("traffic_analysis", "Traffic Analysis", "Analyse traffic patterns to identify and filter attack signatures.",
		TYPE_DETECTION, 1,
		{T_DDOS:18, T_MITM:12, "default":8},
		{"damage":18,"shield":0,"draw":2,"heal":0},
		{"effective":"Sharp analysis! Legitimate users browse, wait, and click naturally. DDoS bots hammer requests robotically. Traffic analysis identifies attack signatures and blocks them.",
		 "neutral":"Traffic analysis helps identify anomalies across various attack scenarios.",
		 "trap":""},
		"Tools: Wireshark (packet analysis), Grafana+Prometheus (traffic dashboards), SIEM platforms (Splunk, Elastic SIEM). Cloud providers have built-in attack dashboards.")

	_card("ip_blacklisting", "IP Blacklisting", "Block known malicious IP addresses and attack source ranges.",
		TYPE_COUNTER, 1,
		{T_DDOS:17, T_BRUTE:12, "default":8},
		{"damage":17,"shield":5,"draw":0,"heal":0},
		{"effective":"Effective tactic! Blocking known attack IPs stops those specific sources. Services like AbuseIPDB track and share malicious IPs across thousands of organisations.",
		 "neutral":"IP blocking can limit traffic from identified malicious sources.",
		 "trap":""},
		"AbuseIPDB.com maintains a crowd-sourced database of malicious IPs. Firewall rules can automatically block entire ranges. Works best combined with rate limiting and CDN protection.")

	_card("incident_response", "Incident Response Plan", "Execute your pre-planned DDoS response procedure.",
		TYPE_RECOVERY, 2,
		{T_DDOS:15, T_RANSOM:12, T_SQLI:10, "default":10},
		{"damage":15,"shield":0,"draw":1,"heal":15},
		{"effective":"Preparation is everything! Knowing exactly who to call, what to enable, and in what order is critical. Minutes saved by having a plan translate directly to less downtime.",
		 "neutral":"Incident response planning is invaluable for handling any security event.",
		 "trap":""},
		"Your DDoS response plan should include: CDN provider emergency contacts, ISP upstream filter requests, executive communication templates, and recovery validation steps.")

	_card("load_balancer", "Load Balancer Setup", "Distribute traffic across multiple servers to absorb attack volume.",
		TYPE_PREVENTION, 2,
		{T_DDOS:16, "default":8},
		{"damage":16,"shield":12,"draw":0,"heal":0},
		{"effective":"Excellent resilience! Load balancers distribute traffic so no single server is overwhelmed. Combined with auto-scaling, your infrastructure expands to meet demand.",
		 "neutral":"Load balancing improves both resilience and performance.",
		 "trap":""},
		"Cloud load balancers: AWS ELB, Google Cloud Load Balancing, Azure Load Balancer. Many support auto-scaling which automatically spins up new servers during traffic spikes.")

	_card("upstream_filtering", "Upstream ISP Filtering", "Work with your ISP to filter attack traffic before it reaches your network.",
		TYPE_COUNTER, 2,
		{T_DDOS:24, "default":5},
		{"damage":24,"shield":10,"draw":0,"heal":0},
		{"effective":"Ultimate infrastructure defence! ISPs can filter attack traffic at the network backbone level — before it even gets close to your servers. Stops terabit-scale attacks.",
		 "neutral":"ISP-level filtering is a specialised but powerful network defence.",
		 "trap":""},
		"Contact your ISP during a DDoS for null-routing or scrubbing services. Specialised DDoS mitigation providers (Arbor Networks, Radware) offer always-on scrubbing centre protection.")

	# --- Trap cards ---
	_card("ignore_traffic", "Ignore the Traffic Spike", "Do nothing and hope the attack stops by itself...",
		TYPE_TRAP, 0,
		{T_DDOS:-15, "default":-10},
		{"damage":-15,"shield":0,"draw":0,"heal":-10},
		{"effective":"","neutral":"",
		 "trap":"Servers completely overloaded! DDoS attacks don't stop on their own — they continue until the attacker runs out of resources or you take active countermeasures."},
		"⚠️ Inaction during a DDoS attack causes maximum downtime. Every minute costs money and reputation. Activate your incident response plan immediately.")

	_card("reboot_server", "Reboot the Server", "Restart the server hoping that fixes the overwhelming traffic...",
		TYPE_TRAP, 0,
		{T_DDOS:-12, "default":-8},
		{"damage":-12,"shield":0,"draw":0,"heal":-5},
		{"effective":"","neutral":"",
		 "trap":"The attack traffic is still there when the server comes back online! Rebooting treats a symptom, not the cause. You need traffic filtering, not a restart."},
		"⚠️ Rebooting during a DDoS just means the server will be immediately overwhelmed again. Address the traffic source first with rate limiting, CDN, or ISP filtering.")


# ================================================================== #
#  DAY 9 — CREDENTIAL STUFFING
# ================================================================== #
func _load_credstuff_cards() -> void:
	_card("mfa_all", "MFA Everywhere", "Enforce multi-factor authentication on every single account.",
		TYPE_COUNTER, 2,
		{T_CREDSTUFF:26, T_BRUTE:18, T_PHISHING:14, "default":10},
		{"damage":26,"shield":12,"draw":0,"heal":0},
		{"effective":"The #1 defence! Even with a correct stolen password, the attacker is stopped dead without the second factor. Enable MFA on EVERYTHING.",
		 "neutral":"MFA is powerful protection in nearly every scenario.",
		 "trap":""},
		"Credential stuffing relies on passwords alone. MFA (authenticator app, hardware key) makes a stolen password useless on its own.")

	_card("unique_passwords", "Unique Passwords", "Ensure every account uses a different, unique password.",
		TYPE_COUNTER, 1,
		{T_CREDSTUFF:24, T_BRUTE:15, "default":8},
		{"damage":24,"shield":8,"draw":0,"heal":0},
		{"effective":"Exactly right! If every password is unique, a breach at one site can't unlock any others. This is the core defence against credential stuffing.",
		 "neutral":"Unique passwords are foundational security hygiene.",
		 "trap":""},
		"Credential stuffing only works because people REUSE passwords. A unique password per site means one breach stays contained to that one site.")

	_card("breach_monitoring", "Breach Monitoring", "Monitor breach databases to detect compromised credentials early.",
		TYPE_DETECTION, 1,
		{T_CREDSTUFF:18, T_PHISHING:8, "default":6},
		{"damage":18,"shield":0,"draw":2,"heal":0},
		{"effective":"Smart! Services like Have I Been Pwned alert you when your credentials appear in a breach, so you can change them before attackers use them.",
		 "neutral":"Breach monitoring gives early warning across many threats.",
		 "trap":""},
		"Free service: haveibeenpwned.com lets you check (and get alerts) if your email or passwords appeared in known data breaches.")

	_card("credential_alert", "Login Anomaly Alerts", "Alert on logins from new devices, locations, or impossible travel.",
		TYPE_DETECTION, 1,
		{T_CREDSTUFF:16, T_BRUTE:12, T_MITM:8, "default":8},
		{"damage":16,"shield":5,"draw":1,"heal":0},
		{"effective":"Great detection! A login from a new country seconds after a local one ('impossible travel') is an obvious takeover signal. Alert and block it.",
		 "neutral":"Anomaly alerts catch suspicious access in many scenarios.",
		 "trap":""},
		"Most services offer login alerts. Enable them on email, banking, and work accounts to catch account takeovers fast.")

# ================================================================== #
#  DAY 10 — ADVANCED PERSISTENT THREAT
# ================================================================== #
func _load_apt_cards() -> void:
	_card("threat_hunting", "Threat Hunting", "Proactively search the network for hidden intruders and anomalies.",
		TYPE_COUNTER, 2,
		{T_APT:24, T_RANSOM:12, "default":8},
		{"damage":24,"shield":0,"draw":1,"heal":0},
		{"effective":"Exactly what APTs fear! Instead of waiting for alarms, you actively hunt for hidden attackers, unusual processes, and stealthy data transfers.",
		 "neutral":"Threat hunting uncovers attackers that automated tools miss.",
		 "trap":""},
		"Threat hunting = proactively looking for intruders rather than waiting for alerts. It's how long-hidden APTs finally get caught.")

	_card("network_segmentation", "Network Segmentation", "Divide the network into isolated zones to contain intrusions.",
		TYPE_PREVENTION, 2,
		{T_APT:22, T_RANSOM:18, T_CREDSTUFF:10, "default":10},
		{"damage":22,"shield":15,"draw":0,"heal":0},
		{"effective":"Brilliant containment! If the network is segmented, a breach in one zone can't reach the crown jewels. It stops attackers moving laterally.",
		 "neutral":"Segmentation limits how far any attack can spread.",
		 "trap":""},
		"Network segmentation splits systems into isolated zones. Even if attackers breach one area, they can't freely reach everything else.")

	_card("zero_trust", "Zero Trust Architecture", "Verify every request — never trust any user or device by default.",
		TYPE_PREVENTION, 2,
		{T_APT:23, T_CREDSTUFF:16, T_SOCIAL:12, "default":10},
		{"damage":23,"shield":14,"draw":0,"heal":0},
		{"effective":"The modern gold standard! Zero Trust assumes the attacker is ALREADY inside, so every request must be verified. Perfect against APTs.",
		 "neutral":"Zero Trust strengthens defences against many advanced threats.",
		 "trap":""},
		"Zero Trust = 'never trust, always verify.' No user or device is trusted by default, even inside the network. It assumes breach and limits damage.")

	_card("log_analysis", "Tamper-Proof Logging", "Centralise logs in a tamper-proof system to detect hidden activity.",
		TYPE_DETECTION, 1,
		{T_APT:20, T_SQLI:10, "default":8},
		{"damage":20,"shield":0,"draw":2,"heal":0},
		{"effective":"Crucial! APTs delete local logs to hide. Centralised, tamper-proof logging means their tracks survive — and reveal the whole intrusion.",
		 "neutral":"Good logging is the backbone of detecting stealthy attacks.",
		 "trap":""},
		"Centralised logging (SIEM) collects logs where attackers can't delete them. It's how investigators reconstruct months-long intrusions.")

	_card("forensics", "Digital Forensics", "Analyse compromised systems to find and remove every backdoor.",
		TYPE_COUNTER, 2,
		{T_APT:21, T_RANSOM:10, "default":7},
		{"damage":21,"shield":0,"draw":0,"heal":10},
		{"effective":"Essential for APTs! Forensics finds every backdoor and persistence mechanism, so the attacker can't simply walk back in after you 'clean up'.",
		 "neutral":"Forensics reveals the full scope of an intrusion.",
		 "trap":""},
		"Digital forensics analyses infected systems to map exactly what the attacker did and find ALL their hidden backdoors — not just the obvious one.")
