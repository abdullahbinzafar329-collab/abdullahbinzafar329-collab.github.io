#requires -Version 5.1
<#
  Biyas Planner website builder.
  Reads config/site.config.json, content/<lang>/<page>.html and templates/layout.html,
  then writes a complete static site to _site/.
#>
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$Out = Join-Path $Root "_site"
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Read-Text([string]$Path) {
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Write-Text([string]$Path, [string]$Text) {
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Text, $Utf8)
}

function Encode([string]$Value) {
    if ($null -eq $Value) { return "" }
    return [System.Net.WebUtility]::HtmlEncode($Value)
}

$Config = (Read-Text (Join-Path $Root "config/site.config.json") | ConvertFrom-Json)
$BaseUrl = $Config.baseUrl.TrimEnd("/")
$Year = (Get-Date).Year
$Lastmod = (Get-Date).ToString("yyyy-MM-dd")

$Pages = @(
    @{ slug = "";                     page = "home";               navEn = "Home";           navUr = "ہوم";              titleEn = "Biyas Planner — Plan Better. Live Intentionally."; titleUr = "بیاس پلانر — بہتر منصوبہ بندی، بامقصد زندگی"; descEn = "The official website of Biyas Planner, an offline-first Android planner for productivity, personal finances, faith and everyday organization. Available in English and Urdu."; descUr = "بیاس پلانر کی سرکاری ویب سائٹ — پروڈکٹیویٹی، ذاتی مالیات، عبادات اور روزمرہ منصوبہ بندی کے لیے آف لائن پہلے اینڈرائیڈ پلانر۔ انگریزی اور اردو میں۔" },
    @{ slug = "features";             page = "features";           navEn = "Features";       navUr = "خصوصیات";          titleEn = "Features — Productivity, Finance, Faith & Personalization | Biyas Planner"; titleUr = "خصوصیات — پروڈکٹیویٹی، مالیات، عبادات اور ذاتی بناؤ | بیاس پلانر"; descEn = "The implemented features of Biyas Planner: dashboard, calendar, tasks, habits, alarms, expenses, ledger, KHAPA budgets, prayer tools, Quran PDF reader, six interface profiles and native widgets."; descUr = "بیاس پلانر کی موجودہ خصوصیات: ڈیش بورڈ، کیلنڈر، ٹاسکس، عادات، الارم، اخراجات، لیجر، خپہ بجٹ، نماز کے اوقات، قرآن پی ڈی ایف، چھ انٹرفیس پروفائلز اور نیٹو ویجٹس۔" },
    @{ slug = "interfaces";           page = "interfaces";         navEn = "Interfaces";     navUr = "انٹرفیس";          titleEn = "Interface Profiles & Customization | Biyas Planner"; titleUr = "انٹرفیس پروفائلز اور ذاتی بناؤ | بیاس پلانر"; descEn = "Explore the six interface profiles in Biyas Planner — Classic Signature, Modern Minimal, Premium Glass, Legacy Blush, Legacy Heritage and Legacy Midnight — and the customization tools behind them."; descUr = "بیاس پلانر کے چھ انٹرفیس پروفائلز — کلاسک سگنیچر، ماڈرن منیمل، پریمیم گلاس، لیگیسی بلش، لیگیسی ہیریٹیج اور لیگیسی مڈنائٹ — اور ان کی تخصیصی خصوصیات۔" },
    @{ slug = "gallery";              page = "gallery";            navEn = "Gallery";       navUr = "گیلری";            titleEn = "App Artwork Gallery | Biyas Planner"; titleUr = "ایپ آرٹ ورک گیلری | بیاس پلانر"; descEn = "A gallery of the 25 built-in background artworks included with Biyas Planner, shown from the actual released app assets."; descUr = "بیاس پلانر کے ساتھ شامل 25 بلٹ اِن بیک گراؤنڈ آرٹ ورکس کی گیلری، اصل ایپ اثاثوں سے۔" },
    @{ slug = "google-integrations";  page = "google";             navEn = "Google";         navUr = "گوگل";             titleEn = "Google Integrations & Data Access | Biyas Planner"; titleUr = "گوگل انٹیگریشن اور ڈیٹا رسائی | بیاس پلانر"; descEn = "How Biyas Planner uses optional Google account authorization, Google Calendar export and encrypted Google Drive backups — the exact scopes, data flows and user controls."; descUr = "بیاس پلانر اختیاری گوگل اکاؤنٹ اجازت، گوگل کیلنڈر ایکسپورٹ اور انکرپٹڈ گوگل ڈرائیو بیک اپ کیسے استعمال کرتا ہے — عین اسکوپس، ڈیٹا کا بہاؤ اور صارف کے اختیارات۔" },
    @{ slug = "api-integrations";     page = "api";                navEn = "Integrations";   navUr = "انٹیگریشن";        titleEn = "API & External Integrations | Biyas Planner"; titleUr = "اے پی آئی اور بیرونی انٹیگریشن | بیاس پلانر"; descEn = "Biyas Planner's optional local API, user-owned backend, outgoing REST connections and signed webhooks. Disabled by default, with no developer-operated cloud."; descUr = "بیاس پلانر کا اختیاری لوکل اے پی آئی، صارف کا اپنا بیک اینڈ، بیرونی REST کنکشنز اور دستخط شدہ ویب ہکس۔ بطور ڈیفالٹ غیر فعال، ڈویلپر کا کوئی کلاؤڈ نہیں۔" },
    @{ slug = "privacy";              page = "privacy";            navEn = "Privacy";       navUr = "پرائیویسی";        titleEn = "Privacy Policy | Biyas Planner"; titleUr = "پرائیویسی پالیسی | بیاس پلانر"; descEn = "The Biyas Planner Privacy Policy: what stays on your device, what is sent to Google or user-configured services, and how to delete your data."; descUr = "بیاس پلانر پرائیویسی پالیسی: کیا آپ کے ڈیوائس پر رہتا ہے، کیا گوگل یا صارف کے مقرر کردہ سروسز کو جاتا ہے، اور ڈیٹا کیسے حذف کریں۔" },
    @{ slug = "terms";                page = "terms";              navEn = "Terms";         navUr = "شرائط";            titleEn = "Terms of Service | Biyas Planner"; titleUr = "شرائطِ استعمال | بیاس پلانر"; descEn = "The Terms of Service for Biyas Planner, an offline-first personal planning application by an individual developer based in Pakistan."; descUr = "بیاس پلانر کی شرائطِ استعمال — پاکستان میں مقیم انفرادی ڈویلپر کی آف لائن پہلے ذاتی منصوبہ بندی ایپلیکیشن۔" },
    @{ slug = "data-deletion";        page = "deletion";           navEn = "Data deletion"; navUr = "ڈیٹا حذف";         titleEn = "Data Deletion & Access Revocation | Biyas Planner"; titleUr = "ڈیٹا حذف اور رسائی منسوخی | بیاس پلانر"; descEn = "How to delete Biyas Planner records, local backups, Google Drive backups, Google Calendar events and external integration credentials."; descUr = "بیاس پلانر کے ریکارڈز، لوکل بیک اپ، گوگل ڈرائیو بیک اپ، گوگل کیلنڈر ایونٹس اور بیرونی انٹیگریشن کی اسناد کیسے حذف کریں۔" },
    @{ slug = "security";             page = "security";           navEn = "Security";      navUr = "سیکیورٹی";         titleEn = "Security & Data Protection | Biyas Planner"; titleUr = "سیکیورٹی اور ڈیٹا تحفظ | بیاس پلانر"; descEn = "The security measures actually implemented in Biyas Planner, their limits, and practical guidance for protecting your planner and backups."; descUr = "بیاس پلانر میں واقعی نافذ سیکیورٹی اقدامات، ان کی حدود، اور اپنے پلانر اور بیک اپ کے تحفظ کے لیے عملی رہنمائی۔" },
    @{ slug = "faq";                  page = "faq";                navEn = "FAQ";           navUr = "سوالات";           titleEn = "Frequently Asked Questions | Biyas Planner"; titleUr = "اکثر پوچھے گئے سوالات | بیاس پلانر"; descEn = "Answers about Biyas Planner's price, offline use, Google account access, data storage, deletion, integrations, availability and iOS plans."; descUr = "بیاس پلانر کی قیمت، آف لائن استعمال، گوگل اکاؤنٹ رسائی، ڈیٹا اسٹوریج، حذف، انٹیگریشن، دستیابی اور آئی او ایس منصوبے سے متعلق جوابات۔" },
    @{ slug = "support";              page = "support";            navEn = "Support";       navUr = "سپورٹ";            titleEn = "Support & Contact | Biyas Planner"; titleUr = "سپورٹ اور رابطہ | بیاس پلانر"; descEn = "Contact details and reporting guidance for Biyas Planner support, privacy questions, bug reports and data deletion requests."; descUr = "بیاس پلانر سپورٹ، پرائیویسی سوالات، بگ رپورٹس اور ڈیٹا حذف کی درخواستوں کے لیے رابطے کی تفصیلات اور رہنمائی۔" },
    @{ slug = "download";             page = "download";           navEn = "Download";      navUr = "ڈاؤن لوڈ";         titleEn = "Download & Availability | Biyas Planner"; titleUr = "ڈاؤن لوڈ اور دستیابی | بیاس پلانر"; descEn = "Current availability of Biyas Planner: the Google Play release is being prepared. Android 8.0 or newer is required. The iOS version is still in development."; descUr = "بیاس پلانر کی موجودہ دستیابی: گوگل پلے ریلیز تیاری میں ہے۔ اینڈرائیڈ 8.0 یا اس سے نیا درکار ہے۔ آئی او ایس ورژن ابھی زیرِ تعمیر ہے۔" }
)

$PageBySlug = @{}
foreach ($p in $Pages) { $PageBySlug[$p.slug] = $p }

function Page-Href([string]$Lang, [string]$Slug) {
    $prefix = if ($Lang -eq "ur") { "/ur/" } else { "/" }
    if ($Slug -eq "") { return "${prefix}index.html" }
    return "${prefix}${Slug}.html"
}
function Page-Url([string]$Lang, [string]$Slug) {
    $prefix = if ($Lang -eq "ur") { "/ur/" } else { "/" }
    if ($Slug -eq "") { return "$BaseUrl$prefix" }
    return "$BaseUrl$prefix$Slug.html"
}

function Mail-Link([string]$Email, [string]$Pending, [string]$Class) {
    if ([string]::IsNullOrWhiteSpace($Email)) {
        return "<span class=""$Class"">" + (Encode $Pending) + "</span>"
    }
    $safe = Encode $Email
    return "<a href=""mailto:$safe"">$safe</a>"
}

$SupportLinkEn = Mail-Link $Config.supportEmail "Support email pending configuration" "contact-pending"
$PrivacyLinkEn = Mail-Link $Config.privacyEmail "Privacy contact email pending configuration" "contact-pending"
$GeneralLinkEn = Mail-Link $Config.generalEmail "General contact email pending configuration" "contact-pending"
$SecurityLinkEn = Mail-Link $Config.securityEmail "Security contact email pending configuration" "contact-pending"
$SupportLinkUr = Mail-Link $Config.supportEmail "سپورٹ ای میل کی ترتیب باقی ہے" "contact-pending"
$PrivacyLinkUr = Mail-Link $Config.privacyEmail "پرائیویسی رابطہ ای میل کی ترتیب باقی ہے" "contact-pending"
$GeneralLinkUr = Mail-Link $Config.generalEmail "عمومی رابطہ ای میل کی ترتیب باقی ہے" "contact-pending"
$SecurityLinkUr = Mail-Link $Config.securityEmail "سیکیورٹی رابطہ ای میل کی ترتیب باقی ہے" "contact-pending"

$ContactMissing = [string]::IsNullOrWhiteSpace($Config.supportEmail) -or [string]::IsNullOrWhiteSpace($Config.privacyEmail)
$ContactNoticeEn = if ($ContactMissing) {
    '<div class="callout rose"><p><strong>Configuration notice.</strong> The support and privacy email addresses are intentionally left blank until the developer supplies them in <code>config/site.config.json</code>. This must be completed before the website is submitted for Google OAuth brand verification or used as the Google Play support and privacy contact.</p></div>'
} else { "" }
$ContactNoticeUr = if ($ContactMissing) {
    '<div class="callout rose"><p><strong>ترتیبات کی اطلاع۔</strong> سپورٹ اور پرائیویسی ای میل پتے جان بوجھ کر خالی چھوڑے گئے ہیں تاکہ ڈویلپر انہیں <code>config/site.config.json</code> میں خود فراہم کر سکیں۔ گوگل اوآتھ برانڈ تصدیق یا گوگل پلے سپورٹ رابطے کے لیے اسے مکمل کرنا لازمی ہے۔</p></div>'
} else { "" }

$PlayLinkEn = if ([string]::IsNullOrWhiteSpace($Config.playStoreUrl)) {
    '<span class="chip">Google Play release in preparation</span>'
} else {
    '<a class="btn btn-primary" href="' + (Encode $Config.playStoreUrl) + '">Open Google Play listing</a>'
}
$PlayLinkUr = if ([string]::IsNullOrWhiteSpace($Config.playStoreUrl)) {
    '<span class="chip">گوگل پلے ریلیز تیاری میں ہے</span>'
} else {
    '<a class="btn btn-primary" href="' + (Encode $Config.playStoreUrl) + '">گوگل پلے لسٹنگ کھولیں</a>'
}

$DeveloperEn = if ([string]::IsNullOrWhiteSpace($Config.developerDisplayName)) { "the independent developer of Biyas Planner" } else { Encode $Config.developerDisplayName }
$DeveloperUr = if ([string]::IsNullOrWhiteSpace($Config.developerDisplayName)) { "بیاس پلانر کے آزاد ڈویلپر" } else { Encode $Config.developerDisplayName }

$Nav = @{
    en = @("Home", "Features", "Interfaces", "Gallery", "Google", "Privacy")
    ur = @("ہوم", "خصوصیات", "انٹرفیس", "گیلری", "گوگل", "پرائیویسی")
}
$NavSlugs = @("", "features", "interfaces", "gallery", "google-integrations", "privacy")

function Build-Nav([string]$Lang, [string]$CurrentSlug, [string]$RootRel) {
    $items = @()
    $labels = $Nav[$Lang]
    for ($i = 0; $i -lt $NavSlugs.Count; $i++) {
        $slug = $NavSlugs[$i]
        $href = Page-Href $Lang $slug
        $current = if ($slug -eq $CurrentSlug) { ' aria-current="page"' } else { "" }
        $items += ('          <a href="' + $href + '"' + $current + '>' + (Encode $labels[$i]) + '</a>')
    }
    return ($items -join "`n")
}

function Build-Footer-Links([string]$Lang, [string]$RootRel) {
    $sets = @{
        en = @{
            product = @(@("features", "Features"), @("interfaces", "Interfaces"), @("gallery", "Gallery"), @("download", "Download"))
            trust = @(@("privacy", "Privacy Policy"), @("terms", "Terms of Service"), @("data-deletion", "Data deletion"), @("security", "Security"))
            connect = @(@("google-integrations", "Google integrations"), @("api-integrations", "API integrations"), @("faq", "FAQ"), @("support", "Support"))
        }
        ur = @{
            product = @(@("features", "خصوصیات"), @("interfaces", "انٹرفیس"), @("gallery", "گیلری"), @("download", "ڈاؤن لوڈ"))
            trust = @(@("privacy", "پرائیویسی پالیسی"), @("terms", "شرائطِ استعمال"), @("data-deletion", "ڈیٹا حذف"), @("security", "سیکیورٹی"))
            connect = @(@("google-integrations", "گوگل انٹیگریشن"), @("api-integrations", "اے پی آئی انٹیگریشن"), @("faq", "سوالات"), @("support", "سپورٹ"))
        }
    }
    $out = @{}
    foreach ($key in @("product", "trust", "connect")) {
        $lines = @()
        foreach ($pair in $sets[$Lang][$key]) {
            $href = Page-Href $Lang $pair[0]
            $lines += ('<li><a href="' + $href + '">' + (Encode $pair[1]) + '</a></li>')
        }
        $out[$key] = ($lines -join "")
    }
    return $out
}

function Build-JsonLd([string]$Lang, [string]$Slug, [string]$Title, [string]$Description, [string]$Canonical) {
    $pageName = if ($Slug -eq "") { "Home" } else { $Title }
    if ($Slug -eq "") {
        $graph = @(
            @{ "@type" = "WebSite"; "name" = $Config.appName; "url" = "$BaseUrl/"; "inLanguage" = @("en", "ur") },
            @{
                "@type" = "SoftwareApplication";
                "name" = $Config.appName;
                "applicationCategory" = "ProductivityApplication";
                "operatingSystem" = "Android " + $Config.minAndroid + "+";
                "softwareVersion" = $Config.androidVersion;
                "description" = $Description;
                "url" = "$BaseUrl/";
                "offers" = @{ "@type" = "Offer"; "price" = "0"; "priceCurrency" = "USD" }
            }
        )
        $obj = @{ "@context" = "https://schema.org"; "@graph" = $graph }
    } else {
        $obj = @{
            "@context" = "https://schema.org";
            "@type" = "WebPage";
            "name" = $pageName;
            "url" = $Canonical;
            "description" = $Description;
            "inLanguage" = $Lang;
            "isPartOf" = @{ "@type" = "WebSite"; "name" = $Config.appName; "url" = "$BaseUrl/" }
        }
    }
    $json = $obj | ConvertTo-Json -Depth 8 -Compress
    return '<script type="application/ld+json">' + $json.Replace("</", "<\/") + '</script>'
}

# Build output
$resolvedOut = [System.IO.Path]::GetFullPath($Out)
$resolvedRoot = [System.IO.Path]::GetFullPath($Root)
if (-not $resolvedOut.StartsWith($resolvedRoot + [System.IO.Path]::DirectorySeparatorChar)) {
    throw "Refusing to delete output outside the repository: $resolvedOut"
}
if (Test-Path $Out) { Remove-Item -LiteralPath $Out -Recurse -Force }
New-Item -ItemType Directory -Path $Out -Force | Out-Null

$layout = Read-Text (Join-Path $Root "templates/layout.html")

foreach ($Lang in @("en", "ur")) {
    foreach ($page in $Pages) {
        $slug = $page.slug
        $fileName = if ($slug -eq "") { "index.html" } else { "$slug.html" }
        $contentPath = Join-Path $Root "content/$Lang/$fileName"
        if (-not (Test-Path $contentPath)) { throw "Missing content file: $contentPath" }
        $body = Read-Text $contentPath

        $rootRel = if ($Lang -eq "ur") { "../" } else { "" }
        $canonical = Page-Url $Lang $slug
        $altLang = if ($Lang -eq "en") { "ur" } else { "en" }
        $altUrl = Page-Url $altLang $slug
        $altEn = Page-Url "en" $slug
        $altUr = Page-Url "ur" $slug

        $title = if ($Lang -eq "en") { $page.titleEn } else { $page.titleUr }
        $description = if ($Lang -eq "en") { $page.descEn } else { $page.descUr }
        $navHtml = Build-Nav $Lang $slug $rootRel
        $footer = Build-Footer-Links $Lang $rootRel
        $jsonld = Build-JsonLd $Lang $slug $title $description $canonical
        $verification = if ([string]::IsNullOrWhiteSpace($Config.searchConsoleVerification)) { "" } else { '<meta name="google-site-verification" content="' + (Encode $Config.searchConsoleVerification) + '">' }

        if ($Lang -eq "en") {
            $fontPreload = '<link rel="preload" href="' + $rootRel + 'assets/fonts/Lora-Variable.ttf" as="font" type="font/ttf" crossorigin><link rel="preload" href="' + $rootRel + 'assets/fonts/Raleway-Variable.ttf" as="font" type="font/ttf" crossorigin>'
            $supportLink = $SupportLinkEn; $privacyLink = $PrivacyLinkEn; $generalLink = $GeneralLinkEn; $securityLink = $SecurityLinkEn
            $developer = $DeveloperEn; $contactNotice = $ContactNoticeEn; $playLink = $PlayLinkEn
            $labels = @{
                skip = "Skip to content"; brandAria = "Biyas Planner home"; brandOfficial = "Official website"; menu = "Menu"; navAria = "Primary navigation"
                altLabel = "اردو"; altLang = "ur"; download = "Download"
                footerIntro = "An offline-first Android planner for productivity, personal finances, faith and everyday organization. English and Urdu."
                footerProduct = "Product"; footerTrust = "Trust"; footerConnect = "Connect"
                footerRights = "Built by an individual developer in Pakistan."
                footerTrademarks = "Biyas Planner is an independent product and is not affiliated with or endorsed by Google. Google, Google Calendar, Google Drive and Google Play are trademarks of Google LLC. Website hosted on GitHub Pages."
                langReturnText = "You previously chose Urdu."; langReturnClose = "Dismiss language suggestion"
            }
        } else {
            $fontPreload = '<link rel="preload" href="' + $rootRel + 'assets/fonts/NotoNastaliqUrdu-Variable.ttf" as="font" type="font/ttf" crossorigin><link rel="preload" href="' + $rootRel + 'assets/fonts/NotoNaskhArabic-Variable.ttf" as="font" type="font/ttf" crossorigin>'
            $supportLink = $SupportLinkUr; $privacyLink = $PrivacyLinkUr; $generalLink = $GeneralLinkUr; $securityLink = $SecurityLinkUr
            $developer = $DeveloperUr; $contactNotice = $ContactNoticeUr; $playLink = $PlayLinkUr
            $labels = @{
                skip = "مرکزی مواد پر جائیں"; brandAria = "بیاس پلانر ہوم"; brandOfficial = "سرکاری ویب سائٹ"; menu = "مینو"; navAria = "بنیادی نیویگیشن"
                altLabel = "English"; altLang = "en"; download = "ڈاؤن لوڈ"
                footerIntro = "پروڈکٹیویٹی، ذاتی مالیات، عبادات اور روزمرہ منصوبہ بندی کے لیے آف لائن پہلے اینڈرائیڈ پلانر۔ انگریزی اور اردو میں۔"
                footerProduct = "پروڈکٹ"; footerTrust = "اعتماد"; footerConnect = "رابطہ"
                footerRights = "پاکستان میں ایک انفرادی ڈویلپر کی تخلیق۔"
                footerTrademarks = "بیاس پلانر ایک آزاد پروڈکٹ ہے اور گوگل سے وابستہ یا گوگل کی طرف سے توثیق شدہ نہیں۔ Google، Google Calendar، Google Drive اور Google Play گوگل LLC کے ٹریڈ مارکس ہیں۔ ویب سائٹ GitHub Pages پر میزبانی کی جاتی ہے۔"
                langReturnText = "آپ نے پہلے اردو منتخب کی تھی۔"; langReturnClose = "زبان کی تجویز بند کریں"
            }
        }

        $body = $body.Replace("{{ROOT}}", $rootRel)
        $body = $body.Replace("{{SUPPORT_EMAIL_LINK}}", $supportLink)
        $body = $body.Replace("{{PRIVACY_EMAIL_LINK}}", $privacyLink)
        $body = $body.Replace("{{GENERAL_EMAIL_LINK}}", $generalLink)
        $body = $body.Replace("{{SECURITY_EMAIL_LINK}}", $securityLink)
        $body = $body.Replace("{{DEVELOPER_NAME}}", $developer)
        $body = $body.Replace("{{CONTACT_NOTICE}}", $contactNotice)
        $body = $body.Replace("{{PLAY_LINK}}", $playLink)
        $body = $body.Replace("{{VERSION}}", (Encode $Config.androidVersion))
        $body = $body.Replace("{{VERSION_CODE}}", (Encode $Config.androidVersionCode))
        $body = $body.Replace("{{PACKAGE_ID}}", (Encode $Config.packageId))
        $body = $body.Replace("{{MIN_ANDROID}}", (Encode $Config.minAndroid))
        $body = $body.Replace("{{BASE_URL}}", $BaseUrl)
        $body = $body.Replace("{{REPO_URL}}", (Encode $Config.repoUrl))
        $body = $body.Replace("{{PRIVACY_EFFECTIVE}}", (Encode $Config.privacyEffective))
        $body = $body.Replace("{{TERMS_EFFECTIVE}}", (Encode $Config.termsEffective))
        $body = $body.Replace("{{LAST_UPDATED}}", (Encode $Config.lastUpdated))
        $body = $body.Replace("{{GOVERNING_LAW}}", (Encode $Config.governingLaw))

        $map = @{
            "LANG" = $Lang
            "DIR" = $(if ($Lang -eq "ur") { "rtl" } else { "ltr" })
            "TITLE" = Encode $title
            "OG_TITLE" = Encode $title
            "DESCRIPTION" = Encode $description
            "CANONICAL" = $canonical
            "ALT_EN" = $altEn
            "ALT_UR" = $altUr
            "ALT_URL" = $altUrl
            "ALT_LANG" = $labels.altLang
            "ALT_LABEL" = $labels.altLabel
            "OG_IMAGE" = "$BaseUrl" + $Config.socialImage
            "OG_LOCALE" = $(if ($Lang -eq "en") { "en_US" } else { "ur_PK" })
            "OG_LOCALE_ALT" = $(if ($Lang -eq "en") { "ur_PK" } else { "en_US" })
            "VERIFICATION_META" = $verification
            "PRELOAD" = $fontPreload
            "JSONLD" = $jsonld
            "ROOT" = $rootRel
            "HOME_URL" = $(if ($Lang -eq "en") { "/index.html" } else { "/ur/index.html" })
            "DOWNLOAD_URL" = $(if ($Lang -eq "en") { "/download.html" } else { "/ur/download.html" })
            "PAGE" = $page.page
            "SKIP" = $labels.skip
            "BRAND_ARIA" = $labels.brandAria
            "BRAND_OFFICIAL" = $labels.brandOfficial
            "MENU" = $labels.menu
            "NAV_ARIA" = $labels.navAria
            "NAV" = $navHtml
            "DOWNLOAD" = $labels.download
            "BODY" = $body
            "APP_NAME" = Encode $Config.appName
            "FOOTER_INTRO" = $labels.footerIntro
            "FOOTER_PRODUCT" = $labels.footerProduct
            "FOOTER_TRUST" = $labels.footerTrust
            "FOOTER_CONNECT" = $labels.footerConnect
            "FOOTER_PRODUCT_LINKS" = $footer.product
            "FOOTER_TRUST_LINKS" = $footer.trust
            "FOOTER_CONNECT_LINKS" = $footer.connect
            "YEAR" = $Year
            "FOOTER_RIGHTS" = $labels.footerRights
            "FOOTER_TRADEMARKS" = $labels.footerTrademarks
            "LANG_RETURN_TEXT" = $labels.langReturnText
            "LANG_RETURN_CLOSE" = $labels.langReturnClose
        }

        $html = $layout
        foreach ($key in $map.Keys) { $html = $html.Replace("{{$key}}", [string]$map[$key]) }
        $langDir = if ($Lang -eq "en") { $Out } else { Join-Path $Out "ur" }
        Write-Text (Join-Path $langDir $fileName) $html
    }
}

# 404 page (English, with a clear link to the Urdu home)
$notFoundBody = @'
<section class="page-hero"><div class="shell narrow"><p class="eyebrow">Error 404</p><h1>This page has moved beyond the planner.</h1><p class="lead">The address you followed does not exist on this website. Return to the homepage, or open the Privacy Policy directly.</p><div class="hero-actions"><a class="btn btn-primary" href="/index.html">Back to home</a><a class="btn btn-ghost" href="/privacy.html">Privacy Policy</a><a class="btn btn-ghost" href="/ur/index.html" lang="ur" hreflang="ur">اردو صفحہ</a></div></div></section>
'@
$nfMap = @{
    LANG = "en"; DIR = "ltr"; TITLE = "Page not found | Biyas Planner"; OG_TITLE = "Page not found | Biyas Planner"
    DESCRIPTION = "The requested page was not found on the Biyas Planner website."
    CANONICAL = "$BaseUrl/404.html"; ALT_EN = "$BaseUrl/404.html"; ALT_UR = "$BaseUrl/ur/"; OG_IMAGE = "$BaseUrl" + $Config.socialImage
    OG_LOCALE = "en_US"; OG_LOCALE_ALT = "ur_PK"; VERIFICATION_META = ""; PRELOAD = ""; JSONLD = ""; ROOT = "/"; PAGE = "404"
    HOME_URL = "/index.html"; DOWNLOAD_URL = "/download.html"
    SKIP = "Skip to content"; BRAND_ARIA = "Biyas Planner home"; BRAND_OFFICIAL = "Official website"; MENU = "Menu"; NAV_ARIA = "Primary navigation"
    NAV = Build-Nav "en" "" "/"; DOWNLOAD = "Download"; BODY = $notFoundBody; APP_NAME = Encode $Config.appName
    FOOTER_INTRO = "An offline-first Android planner for productivity, personal finances, faith and everyday organization."
    FOOTER_PRODUCT = "Product"; FOOTER_TRUST = "Trust"; FOOTER_CONNECT = "Connect"
    FOOTER_PRODUCT_LINKS = (Build-Footer-Links "en" "/").product; FOOTER_TRUST_LINKS = (Build-Footer-Links "en" "/").trust; FOOTER_CONNECT_LINKS = (Build-Footer-Links "en" "/").connect
    YEAR = $Year; FOOTER_RIGHTS = "Built by an individual developer in Pakistan."
    FOOTER_TRADEMARKS = "Biyas Planner is an independent product and is not affiliated with or endorsed by Google. Website hosted on GitHub Pages."
    LANG_RETURN_TEXT = "You previously chose Urdu."; LANG_RETURN_CLOSE = "Dismiss"; ALT_URL = "$BaseUrl/ur/"; ALT_LANG = "ur"; ALT_LABEL = "اردو"
}
$nfHtml = $layout
foreach ($key in $nfMap.Keys) { $nfHtml = $nfHtml.Replace("{{$key}}", [string]$nfMap[$key]) }
Write-Text (Join-Path $Out "404.html") $nfHtml

# Site assets
Copy-Item (Join-Path $Root "assets") (Join-Path $Out "assets") -Recurse -Force

# Static extras
$staticDir = Join-Path $Root "static"
if (Test-Path $staticDir) {
    Get-ChildItem $staticDir -File -Recurse | ForEach-Object {
        $rel = $_.FullName.Substring($staticDir.Length).TrimStart([char[]]@('\', '/'))
        $target = Join-Path $Out $rel
        $dir = Split-Path -Parent $target
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        Copy-Item $_.FullName $target -Force
    }
}

# Sitemap
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$sb.AppendLine('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">')
foreach ($page in $Pages) {
    foreach ($Lang in @("en", "ur")) {
        $loc = Page-Url $Lang $page.slug
        [void]$sb.AppendLine('  <url>')
        [void]$sb.AppendLine('    <loc>' + $loc + '</loc>')
        [void]$sb.AppendLine('    <lastmod>' + $Lastmod + '</lastmod>')
        [void]$sb.AppendLine('    <xhtml:link rel="alternate" hreflang="en" href="' + (Page-Url "en" $page.slug) + '"/>')
        [void]$sb.AppendLine('    <xhtml:link rel="alternate" hreflang="ur" href="' + (Page-Url "ur" $page.slug) + '"/>')
        [void]$sb.AppendLine('    <xhtml:link rel="alternate" hreflang="x-default" href="' + (Page-Url "en" $page.slug) + '"/>')
        [void]$sb.AppendLine('  </url>')
    }
}
[void]$sb.AppendLine('</urlset>')
Write-Text (Join-Path $Out "sitemap.xml") $sb.ToString()

Write-Text (Join-Path $Out "robots.txt") "User-agent: *`nAllow: /`n`nSitemap: $BaseUrl/sitemap.xml`n"
Write-Text (Join-Path $Out ".nojekyll") ""

$manifest = @{
    name = $Config.appName
    short_name = "Biyas"
    description = "Offline-first personal planner for productivity, finances, faith and everyday life."
    start_url = "/"
    display = "standalone"
    background_color = "#0b0710"
    theme_color = "#0b0710"
    icons = @(
        @{ src = "/assets/img/icon-192.png"; sizes = "192x192"; type = "image/png" },
        @{ src = "/assets/img/icon-512.png"; sizes = "512x512"; type = "image/png" }
    )
} | ConvertTo-Json -Depth 6
Write-Text (Join-Path $Out "site.webmanifest") $manifest

$count = (Get-ChildItem $Out -Recurse -File).Count
Write-Host "Built $count files into $Out"
