# App Store listing texts per locale. Limits: subtitle 30, promotionalText 170, keywords 100, description 4000.
META = {
"en-US": dict(
 subtitle="Your Unraid shares in Files",
 promo="Your Unraid shares in the Files app and the Finder, anywhere over HTTPS. For iOS 27, macOS 27, tvOS 27 and visionOS 27.",
 keywords="unraid,nas,files,file provider,shares,smb,cloudflare,docker,server,home server",
 description="""Unraid Drive puts the shares of your Unraid server into the Files app, next to iCloud Drive — on iPhone, iPad and Apple Vision Pro, at home or on the go.

IMPORTANT: the app does nothing on its own. Your Unraid server must run a service such as the free, open-source unraid-gateway container (instructions in the wiki): it is what exposes the shares to the app.

HOW IT WORKS
Install the small open-source unraid-gateway container on your Unraid server, create an Unraid API key, publish the gateway with Cloudflare or any reverse proxy, and add it in the app. Your shares appear under Locations in the Files app: open, save, move, rename and delete files from any app that uses the Files picker.

FEATURES
• Native Files app integration (File Provider): on-demand download, resumable uploads for large files, background sync.
• Per-user access: add your Unraid username and password and see exactly the shares Unraid grants you, read-only where Unraid says so.
• Connection modes: direct HTTPS, or Cloudflare Access with a service token.
• Dashboard: array state and usage, parity check, disk temperatures, shares, gateway container, notifications, CPU and memory.
• Connection test with clear diagnostics, edit server without losing your Files locations.
• Optional iCloud sync of the configuration for effortless device restores.
• Theme System/Light/Dark and interface in 7 languages.
• Demo server to try everything offline.
• No accounts, no analytics, no third-party servers: the app talks only to your gateway.
• Unraid look: Unraid-orange accents, app icon in six colours with light, dark and tinted variants.
• Sync engine like the big cloud drives (with unraid-gateway 0.5+): stable item ids and a change journal, so renames, moves and deletions made anywhere on the NAS reach the Files app within minutes without scanning the shares.
• Shortcuts and Siri: save the clipboard or a file to a share, download a file, list a folder, refresh the locations, test the connection.
• Notifications: an alert when the gateway is unreachable (and when it is back) and when a file could not be uploaded or downloaded; managed from the system settings.
• Walkthrough at every update with what's new, iCloud configuration restore and notification consent.
• Choose which shares to show: after connecting and at any time in the server details, tick the shares to see in Files, in the Finder, in Shortcuts and on Apple TV; the choice travels with the iCloud configuration.
• A Files-style explorer inside the app, on every device: list or icons, sort, search, Info, new folder, upload, rename, move, copy, share, delete; Quick Look plus an mpv player (MKV, AVI, WebM, FLAC…), and readers for EPUB books, CBZ comics and ZIP archives.

FOR IOS 27, MACOS 27, TVOS 27 AND VISIONOS 27
Version 1.5 is designed for iOS and iPadOS 27, macOS 27, tvOS 27 and visionOS 27, with the current system look on every device; it also runs on iOS/iPadOS/tvOS 17, macOS 14 and visionOS 1 or later. New: shareable diagnostics and log, device registration that heals itself, secrets never deleted by the app, a clear Files/Finder location status with the right remedy.

ON THE MAC
The same app (universal purchase) puts the shares in the Finder sidebar like the other cloud drives, with a menu bar panel: sync status, activity (downloads, uploads, renames, deletions), Unraid notifications, pause/resume, offline files, error list, launch at login and a menu-bar-only mode.

REQUIREMENTS
An Unraid server (7.2 or newer) running the free unraid-gateway container, and a way to reach it over HTTPS from outside your home (Cloudflare recommended). Full step-by-step guide in the wiki linked below.

Unraid Drive is an independent project and is not affiliated with Lime Technology / Unraid."""),
"it": dict(
 subtitle="Le share Unraid in File",
 promo="Le tue share Unraid nell’app File, ovunque. Per iOS 27, macOS 27, tvOS 27 e visionOS 27.",
 keywords="unraid,nas,file,file provider,share,smb,cloudflare,docker,server,server casa",
 description="""Unraid Drive porta le share del tuo server Unraid nell’app File, accanto a iCloud Drive: su iPhone, iPad e Apple Vision Pro, a casa o fuori.

IMPORTANTE: l’app da sola non fa nulla. Sul server Unraid serve un servizio come il container gratuito e open source unraid-gateway (istruzioni nella wiki): è lui che espone le share all’app.

COME FUNZIONA
Installa sul tuo server Unraid il piccolo container open source unraid-gateway, crea una chiave API Unraid, pubblica il gateway con Cloudflare o con un qualsiasi reverse proxy e aggiungilo nell’app. Le tue share compaiono tra le Posizioni dell’app File: apri, salva, sposta, rinomina ed elimina file da qualsiasi app che usa il selettore di File.

FUNZIONI
• Integrazione nativa con l’app File (File Provider): download su richiesta, upload riprendibili per i file grandi, sincronizzazione in background.
• Accesso per utente: inserisci utente e password Unraid e vedi esattamente le share che Unraid ti concede, in sola lettura dove Unraid lo prevede.
• Modalità di connessione: HTTPS diretto oppure Cloudflare Access con service token.
• Dashboard: stato e uso dell’array, controllo parità, temperature dei dischi, share, container del gateway, notifiche, CPU e memoria.
• Test di connessione con diagnosi chiare, modifica del server senza perdere le posizioni in File.
• Sincronizzazione iCloud opzionale della configurazione per ripristini senza fatica.
• Tema Sistema/Chiaro/Scuro e interfaccia in 7 lingue.
• Server demo per provare tutto offline.
• Nessun account, nessuna analisi, nessun server di terzi: l’app parla solo con il tuo gateway.
• Look Unraid: accenti arancione Unraid, icona in sei colori con varianti chiara, scura e tinta.
• Motore di sincronizzazione come i grandi cloud (con unraid-gateway 0.5+): id stabili e journal delle modifiche, così rinomine, spostamenti ed eliminazioni fatti ovunque sul NAS arrivano nell’app File in pochi minuti senza scansioni.
• Comandi rapidi e Siri: salva gli appunti o un file in una share, scarica un file, elenca una cartella, aggiorna le posizioni, test di connessione.
• Notifiche: avviso quando il gateway non è raggiungibile (e quando torna) e quando un file non è stato caricato o scaricato; si gestiscono dalle impostazioni di sistema.
• Walkthrough a ogni aggiornamento con novità, ripristino della configurazione da iCloud e consenso alle notifiche.
• Scegli quali share mostrare: dopo la connessione e in ogni momento nei dettagli del server, spunta le share da vedere in File, nel Finder, nei Comandi rapidi e su Apple TV; la scelta viaggia con la configurazione iCloud.
• Explorer di file nell’app in stile File, su tutti i dispositivi: elenco o icone, ordinamento, ricerca, informazioni, nuova cartella, caricamento, rinomina, sposta, copia, condividi, elimina; Quick Look più lettore mpv (MKV, AVI, WebM, FLAC…), lettori EPUB, fumetti CBZ e archivi ZIP.

PER IOS 27, MACOS 27, TVOS 27 E VISIONOS 27
La versione 1.5 è progettata per iOS e iPadOS 27, macOS 27, tvOS 27 e visionOS 27, con l’aspetto di sistema attuale su ogni dispositivo; funziona anche da iOS/iPadOS/tvOS 17, macOS 14 e visionOS 1. Novità: diagnostica e log condivisibili, registrazione del dispositivo che si ripara da sola, segreti mai cancellati dall’app, stato chiaro della posizione File/Finder con il rimedio giusto.

SU MAC
La stessa app (acquisto universale) porta le share nella barra laterale del Finder come gli altri cloud drive, con un pannello nella barra dei menu: stato della sincronizzazione, attività (download, upload, rinomine, eliminazioni), notifiche Unraid, pausa/ripresa, file offline, elenco errori, apertura al login e modalità solo barra dei menu.

REQUISITI
Un server Unraid (7.2 o successivo) con il container gratuito unraid-gateway e un modo per raggiungerlo in HTTPS da fuori casa (consigliato Cloudflare). Guida passo passo completa nella wiki indicata sotto.

Unraid Drive è un progetto indipendente e non è affiliato a Lime Technology / Unraid."""),
"es": dict(
 subtitle="Recursos Unraid en Archivos",
 promo="Tus recursos compartidos de Unraid en la app Archivos, donde estés. Para iOS 27, macOS 27, tvOS 27 y visionOS 27.",
 keywords="unraid,nas,archivos,file provider,recursos,smb,cloudflare,docker,servidor,servidor casero",
 description="""Unraid Drive lleva los recursos compartidos de tu servidor Unraid a la app Archivos, junto a iCloud Drive: en iPhone, iPad y Apple Vision Pro, en casa o fuera.

IMPORTANTE: la app por sí sola no hace nada. En el servidor Unraid hace falta un servicio como el contenedor gratuito y de código abierto unraid-gateway (instrucciones en la wiki): es el que expone los recursos compartidos a la app.

CÓMO FUNCIONA
Instala en tu servidor Unraid el pequeño contenedor de código abierto unraid-gateway, crea una clave API de Unraid, publica el gateway con Cloudflare o cualquier proxy inverso y añádelo en la app. Tus recursos aparecen en Ubicaciones de la app Archivos: abre, guarda, mueve, renombra y elimina archivos desde cualquier app que use el selector de Archivos.

FUNCIONES
• Integración nativa con la app Archivos (File Provider): descarga bajo demanda, subidas reanudables para archivos grandes, sincronización en segundo plano.
• Acceso por usuario: introduce tu usuario y contraseña de Unraid y ve exactamente los recursos que Unraid te concede, de solo lectura donde Unraid lo indique.
• Modos de conexión: HTTPS directo o Cloudflare Access con service token.
• Panel: estado y uso del array, comprobación de paridad, temperatura de discos, recursos compartidos, contenedor del gateway, notificaciones, CPU y memoria.
• Prueba de conexión con diagnósticos claros; edita el servidor sin perder tus ubicaciones en Archivos.
• Sincronización opcional de la configuración con iCloud para restaurar sin esfuerzo.
• Tema Sistema/Claro/Oscuro e interfaz en 7 idiomas.
• Servidor demo para probarlo todo sin conexión.
• Sin cuentas, sin analíticas, sin servidores de terceros: la app solo habla con tu gateway.
• Motor de sincronización como los grandes servicios en la nube (con unraid-gateway 0.5+): ids estables y diario de cambios, así los renombrados, movimientos y borrados hechos en el NAS llegan a Archivos en minutos sin escanear los recursos.
• Atajos y Siri: guarda el portapapeles o un archivo en un recurso compartido, descarga un archivo, lista una carpeta, actualiza las ubicaciones, prueba la conexión.
• Notificaciones: aviso cuando el gateway no responde (y cuando vuelve) y cuando un archivo no se pudo subir o descargar; se gestionan desde los ajustes del sistema.
• Recorrido en cada actualización con las novedades, restauración de la configuración desde iCloud y permiso de notificaciones.
• Elige qué recursos compartidos mostrar: tras conectar y en cualquier momento en los detalles del servidor, marca los que quieres ver en Archivos, el Finder, Atajos y el Apple TV; la elección viaja con la configuración de iCloud.
• Explorador de archivos en la app al estilo de Archivos, en todos los dispositivos: lista o iconos, orden, búsqueda, información, nueva carpeta, subida, renombrar, mover, copiar, compartir, eliminar; Vista rápida más reproductor mpv (MKV, AVI, WebM, FLAC…), lectores de EPUB, cómics CBZ y archivos ZIP.

PARA IOS 27, MACOS 27, TVOS 27 Y VISIONOS 27
La versión 1.5 está diseñada para iOS y iPadOS 27, macOS 27, tvOS 27 y visionOS 27, con el aspecto actual del sistema; también funciona desde iOS/iPadOS/tvOS 17, macOS 14 y visionOS 1.

EN EL MAC
La misma app (compra universal) lleva los recursos compartidos a la barra lateral del Finder como los demás cloud drives, con un panel en la barra de menús: estado de la sincronización, actividad (descargas, subidas, renombrados, eliminaciones), notificaciones de Unraid, pausa/reanudación, archivos sin conexión, lista de errores, apertura al iniciar sesión y modo solo barra de menús.

REQUISITOS
Un servidor Unraid (7.2 o posterior) con el contenedor gratuito unraid-gateway y una forma de alcanzarlo por HTTPS desde fuera de casa (se recomienda Cloudflare). Guía paso a paso completa en la wiki enlazada abajo.

Unraid Drive es un proyecto independiente y no está afiliado a Lime Technology / Unraid."""),
"fr": dict(
 subtitle="Partages Unraid dans Fichiers",
 promo="Vos partages Unraid dans l’app Fichiers, partout. Pour iOS 27, macOS 27, tvOS 27 et visionOS 27.",
 keywords="unraid,nas,fichiers,file provider,partages,smb,cloudflare,docker,serveur,serveur maison",
 description="""Unraid Drive place les partages de votre serveur Unraid dans l’app Fichiers, à côté d’iCloud Drive : sur iPhone, iPad et Apple Vision Pro, à la maison ou en déplacement.

IMPORTANT : l’app seule ne fait rien. Le serveur Unraid doit exécuter un service tel que le conteneur gratuit et open source unraid-gateway (instructions dans le wiki) : c’est lui qui expose les partages à l’app.

COMMENT ÇA MARCHE
Installez sur votre serveur Unraid le petit conteneur open source unraid-gateway, créez une clé API Unraid, publiez la passerelle avec Cloudflare ou n’importe quel reverse proxy, puis ajoutez-la dans l’app. Vos partages apparaissent dans les Emplacements de l’app Fichiers : ouvrez, enregistrez, déplacez, renommez et supprimez des fichiers depuis toute app utilisant le sélecteur Fichiers.

FONCTIONS
• Intégration native à l’app Fichiers (File Provider) : téléchargement à la demande, envois reprenables pour les gros fichiers, synchronisation en arrière-plan.
• Accès par utilisateur : saisissez votre utilisateur et mot de passe Unraid et voyez exactement les partages qu’Unraid vous accorde, en lecture seule là où Unraid le prévoit.
• Modes de connexion : HTTPS direct ou Cloudflare Access avec service token.
• Tableau de bord : état et remplissage de la grappe, contrôle de parité, températures des disques, partages, conteneur de la passerelle, notifications, CPU et mémoire.
• Synchronisation iCloud facultative de la configuration pour des restaurations sans effort.
• Serveur démo pour tout essayer hors ligne.
• Aucun compte, aucune analyse, aucun serveur tiers : l’app ne parle qu’à votre passerelle.
• Actualisation en arrière-plan : les emplacements Fichiers restent synchronisés même après un redémarrage de la passerelle.
• Moteur de synchronisation à la manière des grands clouds (avec unraid-gateway 0.5+) : identifiants stables et journal des changements, les renommages, déplacements et suppressions faits sur le NAS arrivent dans Fichiers en quelques minutes sans parcourir les partages.
• Raccourcis et Siri : enregistrez le presse-papiers ou un fichier dans un partage, téléchargez un fichier, listez un dossier, actualisez les emplacements, testez la connexion.
• Notifications : alerte quand la passerelle est injoignable (et quand elle revient) et quand un fichier n’a pu être envoyé ou téléchargé ; gérées depuis les réglages système.
• Visite guidée à chaque mise à jour avec les nouveautés, restauration de la configuration depuis iCloud et autorisation des notifications.
• Choisissez les partages à afficher : après la connexion et à tout moment dans les détails du serveur, cochez ceux à voir dans Fichiers, le Finder, Raccourcis et sur l’Apple TV ; le choix suit la configuration iCloud.
• Explorateur de fichiers dans l’app, façon Fichiers, sur tous les appareils : liste ou icônes, tri, recherche, infos, nouveau dossier, envoi, renommer, déplacer, copier, partager, supprimer ; Coup d’œil plus lecteur mpv (MKV, AVI, WebM, FLAC…), lecteurs EPUB, BD CBZ et archives ZIP.

POUR IOS 27, MACOS 27, TVOS 27 ET VISIONOS 27
La version 1.5 est conçue pour iOS et iPadOS 27, macOS 27, tvOS 27 et visionOS 27, avec l’apparence système actuelle ; elle fonctionne aussi dès iOS/iPadOS/tvOS 17, macOS 14 et visionOS 1.

SUR MAC
La même app (achat universel) place les partages dans la barre latérale du Finder comme les autres cloud drives, avec un panneau dans la barre des menus : état de la synchronisation, activité (téléchargements, envois, renommages, suppressions), notifications Unraid, pause/reprise, fichiers hors ligne, liste des erreurs, ouverture à la connexion et mode barre des menus seule.

PRÉREQUIS
Un serveur Unraid (7.2 ou plus récent) avec le conteneur gratuit unraid-gateway et un moyen de l’atteindre en HTTPS depuis l’extérieur (Cloudflare recommandé). Guide complet pas à pas dans le wiki ci-dessous.

Unraid Drive est un projet indépendant, non affilié à Lime Technology / Unraid."""),
"de": dict(
 subtitle="Unraid-Freigaben in Dateien",
 promo="Deine Unraid-Freigaben in der Dateien-App, überall. Für iOS 27, macOS 27, tvOS 27 und visionOS 27.",
 keywords="unraid,nas,dateien,file provider,freigaben,smb,cloudflare,docker,server,heimserver",
 description="""Unraid Drive bringt die Freigaben deines Unraid-Servers in die Dateien-App, neben iCloud Drive: auf iPhone, iPad und Apple Vision Pro, zu Hause oder unterwegs.

WICHTIG: Die App allein tut nichts. Auf dem Unraid-Server muss ein Dienst wie der kostenlose Open-Source-Container unraid-gateway laufen (Anleitung im Wiki): Er stellt der App die Freigaben bereit.

SO FUNKTIONIERT ES
Installiere den kleinen Open-Source-Container unraid-gateway auf deinem Unraid-Server, erstelle einen Unraid-API-Schlüssel, veröffentliche das Gateway über Cloudflare oder einen beliebigen Reverse Proxy und füge es in der App hinzu. Deine Freigaben erscheinen unter Orte in der Dateien-App: Öffne, sichere, verschiebe, benenne um und lösche Dateien aus jeder App, die die Dateien-Auswahl nutzt.

FUNKTIONEN
• Native Integration in die Dateien-App (File Provider): Download bei Bedarf, fortsetzbare Uploads für große Dateien, Synchronisierung im Hintergrund.
• Zugriff pro Benutzer: Gib Unraid-Benutzername und -Passwort ein und sieh genau die Freigaben, die Unraid dir gewährt, schreibgeschützt wo Unraid es vorsieht.
• Verbindungsarten: direktes HTTPS oder Cloudflare Access mit Service Token.
• Dashboard: Array-Status und -Belegung, Paritätsprüfung, Festplattentemperaturen, Freigaben, Gateway-Container, Mitteilungen, CPU und Speicher.
• Verbindungstest mit klarer Diagnose; Server bearbeiten, ohne die Orte in Dateien zu verlieren.
• Optionale iCloud-Synchronisierung der Konfiguration für mühelose Wiederherstellungen.
• Design System/Hell/Dunkel und Oberfläche in 7 Sprachen.
• Demo-Server, um alles offline auszuprobieren.
• Keine Konten, keine Analysen, keine Drittserver: Die App spricht nur mit deinem Gateway.
• Unraid-Look: Akzente in Unraid-Orange, App-Symbol in sechs Farben mit heller, dunkler und getönter Variante.
• Synchronisierung wie bei den großen Cloud-Diensten (mit unraid-gateway 0.5+): stabile Objekt-IDs und ein Änderungsjournal, sodass Umbenennungen, Verschiebungen und Löschungen auf dem NAS binnen Minuten in der Dateien-App erscheinen, ohne die Freigaben zu durchsuchen.
• Kurzbefehle und Siri: Zwischenablage oder Datei in eine Freigabe sichern, Datei laden, Ordner auflisten, Orte aktualisieren, Verbindung testen.
• Mitteilungen: Hinweis, wenn das Gateway nicht erreichbar ist (und wenn es zurück ist) und wenn eine Datei nicht hoch- oder heruntergeladen werden konnte; verwaltet in den Systemeinstellungen.
• Einführung bei jedem Update mit den Neuerungen, Wiederherstellung der Konfiguration aus iCloud und Mitteilungsfreigabe.
• Wähle, welche Freigaben angezeigt werden: nach dem Verbinden und jederzeit in den Serverdetails hakst du die Freigaben für Dateien, Finder, Kurzbefehle und Apple TV ab; die Auswahl reist mit der iCloud-Konfiguration.
• Datei-Explorer in der App im Stil von „Dateien“, auf allen Geräten: Liste oder Symbole, Sortierung, Suche, Info, neuer Ordner, Hochladen, Umbenennen, Bewegen, Kopieren, Teilen, Löschen; Übersicht plus mpv-Player (MKV, AVI, WebM, FLAC …), Reader für EPUB, CBZ-Comics und ZIP-Archive.

FÜR IOS 27, MACOS 27, TVOS 27 UND VISIONOS 27
Version 1.5 ist für iOS und iPadOS 27, macOS 27, tvOS 27 und visionOS 27 gestaltet, mit dem aktuellen Systemlook; sie läuft auch ab iOS/iPadOS/tvOS 17, macOS 14 und visionOS 1.

AUF DEM MAC
Dieselbe App (Universalkauf) bringt die Freigaben wie die anderen Cloud-Laufwerke in die Finder-Seitenleiste, mit einem Menüleisten-Panel: Synchronisierungsstatus, Aktivität (Downloads, Uploads, Umbenennungen, Löschungen), Unraid-Mitteilungen, Pause/Fortsetzen, Offline-Dateien, Fehlerliste, Start beim Anmelden und Nur-Menüleiste-Modus.

VORAUSSETZUNGEN
Ein Unraid-Server (7.2 oder neuer) mit dem kostenlosen Container unraid-gateway und ein Weg, ihn von außen per HTTPS zu erreichen (Cloudflare empfohlen). Vollständige Schritt-für-Schritt-Anleitung im unten verlinkten Wiki.

Unraid Drive ist ein unabhängiges Projekt und nicht mit Lime Technology / Unraid verbunden."""),
"zh-Hans": dict(
 subtitle="Unraid 共享，尽在“文件”",
 promo="随时随地在“文件”应用中访问你的 Unraid 共享。适用于 iOS 27、macOS 27、tvOS 27 和 visionOS 27。",
 keywords="unraid,nas,文件,file provider,共享,smb,cloudflare,docker,服务器,家庭服务器",
 description="""Unraid Drive 把你 Unraid 服务器上的共享文件夹带入“文件”应用，与 iCloud 云盘并列：在 iPhone、iPad 和 Apple Vision Pro 上，在家或外出时都可使用。

重要提示：本应用本身无法独立工作。Unraid 服务器上需要运行类似 unraid-gateway 的服务（免费开源容器，说明见 wiki），由它向应用提供共享。

工作原理
在 Unraid 服务器上安装小巧的开源容器 unraid-gateway，创建一个 Unraid API 密钥，通过 Cloudflare 或任意反向代理发布网关，然后在应用中添加它。你的共享会出现在“文件”应用的“位置”中：可以从任何使用“文件”选择器的应用打开、存储、移动、重命名和删除文件。

功能
• 原生“文件”应用集成（File Provider）：按需下载、大文件断点续传、后台同步。
• 按用户访问：输入 Unraid 用户名和密码，只看到 Unraid 授权给你的共享，Unraid 设为只读的保持只读。
• 连接方式：直接 HTTPS，或使用 Service Token 的 Cloudflare Access。
• 仪表盘：阵列状态与用量、校验检查、硬盘温度、共享、网关容器、通知、CPU 和内存。
• 连接测试提供清晰诊断；编辑服务器不会丢失“文件”中的位置。
• 可选的 iCloud 配置同步，轻松恢复设备。
• 跟随系统/浅色/深色主题，界面支持 7 种语言。
• 演示服务器，可离线体验全部功能。
• 无账户、无分析、无第三方服务器：应用只与你的网关通信。
• Unraid 风格：Unraid 橙色强调色，六种颜色的应用图标，支持浅色、深色和着色变体。
• 与主流云盘一致的同步引擎（配合 unraid-gateway 0.5+）：稳定的项目 ID 和变更日志，在 NAS 上任意位置进行的重命名、移动和删除都会在几分钟内出现在“文件”应用中，无需扫描共享。
• 快捷指令与 Siri：将剪贴板或文件保存到共享、下载文件、列出文件夹、刷新位置、测试连接。
• 通知：网关不可达（及恢复）时和文件无法上传或下载时提醒；在系统设置中管理。
• 每次更新后的引导：新功能介绍、从 iCloud 恢复配置、通知授权。
• 选择要显示的共享：连接后以及随时在服务器详情中勾选要在“文件”、“访达”、快捷指令和 Apple TV 中看到的共享；选择随 iCloud 配置同步。
• 应用内“文件”风格的文件浏览器，支持所有设备：列表或图标、排序、搜索、简介、新建文件夹、上传、重命名、移动、拷贝、共享、删除；快速查看加 mpv 播放器（MKV、AVI、WebM、FLAC…），以及 EPUB、CBZ 漫画和 ZIP 阅读器。

适用于 iOS 27、macOS 27、tvOS 27 和 visionOS 27
1.5 版专为 iOS 与 iPadOS 27、macOS 27、tvOS 27 和 visionOS 27 设计，在每台设备上呈现当前系统外观；同时支持 iOS/iPadOS/tvOS 17、macOS 14 和 visionOS 1 及更高版本。新增：可分享的诊断与日志、可自我修复的设备注册、App 绝不删除密钥、“文件”/Finder 位置状态清晰并给出正确的解决办法。

在 Mac 上
同一个应用（通用购买）像其他云盘一样把共享放入“访达”边栏，并提供菜单栏面板：同步状态、活动（下载、上传、重命名、删除）、Unraid 通知、暂停/恢复、离线文件、错误列表、登录时启动以及仅菜单栏模式。

要求
一台运行免费容器 unraid-gateway 的 Unraid 服务器（7.2 或更新版本），以及一种可从家庭网络外通过 HTTPS 访问它的方式（推荐 Cloudflare）。完整的分步指南见下方 wiki 链接。

Unraid Drive 是独立项目，与 Lime Technology / Unraid 无关。"""),
"ar": dict(
 subtitle="مجلدات Unraid في الملفات",
 promo="مجلدات Unraid المشتركة في تطبيق الملفات، في أي مكان. لأنظمة iOS 27 وmacOS 27 وtvOS 27 وvisionOS 27.",
 keywords="unraid,nas,ملفات,file provider,مجلدات,smb,cloudflare,docker,خادم,خادم منزلي",
 description="""يضع Unraid Drive المجلدات المشتركة لخادم Unraid الخاص بك في تطبيق الملفات بجوار iCloud Drive: على iPhone وiPad وApple Vision Pro، في المنزل أو أثناء التنقل.

مهم: التطبيق وحده لا يعمل. يحتاج خادم Unraid إلى خدمة مثل حاوية unraid-gateway المجانية مفتوحة المصدر (التعليمات في الويكي): فهي التي تعرض المشاركات للتطبيق.

كيف يعمل
ثبّت الحاوية الصغيرة مفتوحة المصدر unraid-gateway على خادم Unraid، وأنشئ مفتاح API لـ Unraid، وانشر البوابة عبر Cloudflare أو أي وكيل عكسي، ثم أضفها في التطبيق. تظهر مجلداتك المشتركة ضمن المواقع في تطبيق الملفات: افتح الملفات واحفظها وانقلها وأعد تسميتها واحذفها من أي تطبيق يستخدم منتقي الملفات.

الميزات
• تكامل أصيل مع تطبيق الملفات (File Provider): تنزيل عند الطلب، رفع قابل للاستئناف للملفات الكبيرة، مزامنة في الخلفية.
• وصول لكل مستخدم: أدخل اسم مستخدم Unraid وكلمة المرور لترى بالضبط المجلدات التي يمنحك Unraid إياها، للقراءة فقط حيث يحدد Unraid ذلك.
• أوضاع الاتصال: HTTPS مباشر أو Cloudflare Access برمز خدمة.
• لوحة معلومات: حالة المصفوفة واستخدامها، فحص التكافؤ، درجات حرارة الأقراص، المجلدات المشتركة، حاوية البوابة، الإشعارات، المعالج والذاكرة.
• اختبار اتصال بتشخيص واضح؛ عدّل الخادم دون فقدان مواقعك في الملفات.
• مزامنة اختيارية للإعدادات عبر iCloud لاستعادة الجهاز بسهولة.
• سمة النظام/فاتح/داكن وواجهة بسبع لغات.
• خادم تجريبي لتجربة كل شيء دون اتصال.
• لا حسابات ولا تحليلات ولا خوادم خارجية: يتواصل التطبيق مع بوابتك فقط.
• مظهر Unraid: لمسات برتقالية بلون Unraid، وأيقونة بستة ألوان مع متغيرات فاتحة وداكنة وملوّنة.
• تحديث في الخلفية: تبقى المواقع في تطبيق الملفات متزامنة حتى بعد إعادة تشغيل البوابة.
• محرك مزامنة مثل خدمات التخزين السحابي الكبيرة (مع unraid-gateway 0.5+): معرّفات ثابتة وسجل تغييرات، فتصل عمليات إعادة التسمية والنقل والحذف على NAS إلى تطبيق الملفات خلال دقائق دون فحص المجلدات.
• الاختصارات وSiri: احفظ الحافظة أو ملفًا في مشاركة، نزّل ملفًا، اعرض مجلدًا، حدّث المواقع، اختبر الاتصال.
• الإشعارات: تنبيه عند تعذّر الوصول إلى البوابة (وعند عودتها) وعند فشل رفع ملف أو تنزيله؛ تُدار من إعدادات النظام.
• جولة تعريفية مع كل تحديث تعرض الجديد وتستعيد الإعدادات من iCloud وتطلب إذن الإشعارات.
• اختر المشاركات التي تريد عرضها: بعد الاتصال وفي أي وقت من تفاصيل الخادم، حدّد المشاركات التي تظهر في الملفات وFinder والاختصارات وApple TV؛ ينتقل الاختيار مع إعدادات iCloud.
• مستعرض ملفات داخل التطبيق بأسلوب «الملفات» على كل الأجهزة: قائمة أو أيقونات، ترتيب، بحث، معلومات، مجلد جديد، رفع، إعادة تسمية، نقل، نسخ، مشاركة، حذف؛ نظرة سريعة مع مشغّل mpv (MKV وAVI وWebM وFLAC…) وقارئات EPUB وقصص CBZ وأرشيفات ZIP.

لأنظمة iOS 27 وmacOS 27 وtvOS 27 وvisionOS 27
صُمّم الإصدار 1.5 لأنظمة iOS وiPadOS 27 وmacOS 27 وtvOS 27 وvisionOS 27 بمظهر النظام الحالي على كل جهاز؛ ويعمل أيضًا بدءًا من iOS/iPadOS/tvOS 17 وmacOS 14 وvisionOS 1. الجديد: تشخيص وسجل يمكن مشاركتهما، تسجيل جهاز يصلح نفسه، أسرار لا يحذفها التطبيق أبدًا، وحالة واضحة لموقع الملفات/Finder مع العلاج الصحيح.

على Mac
التطبيق نفسه (شراء موحّد) يضع المشاركات في الشريط الجانبي لـ Finder مثل بقية خدمات التخزين السحابي، مع لوحة في شريط القوائم: حالة المزامنة، النشاط (التنزيلات والرفع وإعادة التسمية والحذف)، إشعارات Unraid، الإيقاف المؤقت/الاستئناف، الملفات دون اتصال، قائمة الأخطاء، التشغيل عند تسجيل الدخول ووضع شريط القوائم فقط.

المتطلبات
خادم Unraid (‏7.2 أو أحدث) يشغّل الحاوية المجانية unraid-gateway، وطريقة للوصول إليه عبر HTTPS من خارج المنزل (يُنصح بـ Cloudflare). دليل كامل خطوة بخطوة في الويكي المرتبط أدناه.

Unraid Drive مشروع مستقل وغير تابع لـ Lime Technology / Unraid."""),
}
for l, m in META.items():
    assert len(m["subtitle"]) <= 30, (l, "subtitle", len(m["subtitle"]))
    assert len(m["promo"]) <= 170, (l, "promo", len(m["promo"]))
    assert len(m["keywords"]) <= 100, (l, "keywords", len(m["keywords"]))
    assert len(m["description"]) <= 4000, (l, "description", len(m["description"]))

# "What's New" for the 1.4 update (build 42). Limit 4000.
# App Store "What's New": always the same generic sentence (user rule, 2/11/2026). The details of each
# release live in changelog.md / GitHub releases and in RELEASE_NOTES below (TestFlight "What to test").
WHATS_NEW = {
'en-US': '• We update the app regularly to fix bugs, optimize performance and improve the experience.',
'it': '• Aggiorniamo regolarmente l’app per correggere i bug, ottimizzare le prestazioni e migliorare l’esperienza.',
'es-ES': '• Actualizamos la app con regularidad para corregir errores, optimizar el rendimiento y mejorar la experiencia.',
'fr-FR': '• Nous mettons régulièrement à jour l’app pour corriger les bugs, optimiser les performances et améliorer l’expérience.',
'de-DE': '• Wir aktualisieren die App regelmäßig, um Fehler zu beheben, die Leistung zu optimieren und das Erlebnis zu verbessern.',
'zh-Hans': '• 我们会定期更新 App，以修复错误、优化性能并改善使用体验。',
'ar-SA': '• نحدّث التطبيق بانتظام لإصلاح الأخطاء وتحسين الأداء والارتقاء بالتجربة.',
}

# Detailed notes of the recent releases, for TestFlight testers only (AppStore/testflight_notes.py).
RELEASE_NOTES = {
'en-US': '• 1.5.8: Settings are laid out like the system Settings app: on iPhone a list of topics (Profiles, General, iCloud, Diagnostics, App info), each opening its own page; on iPad, Vision Pro, Mac and the open iPhone Duo two columns, topics on the left and the chosen one on the right. Explanations are behind the (i) button of each page.\n• 1.5.7: System information shows the memory really in use (total minus available, as on the Unraid dashboard): until now it counted the file cache and the ZFS ARC too and looked almost full. The server dashboard labels (CPU load, memory, used space) are translated.\n• 1.5.6: The configuration synced through iCloud is now encrypted, with a password kept in iCloud Keychain (Settings › iCloud › Configuration password); credentials are kept in the Keychain on each device. Apple TV pairing uses an 8-character code. The Shortcuts actions that read or write files need the device unlocked.\n• 1.5.5: The Files app and the Finder no longer look for a trash in Unraid Drive locations (the NAS has none: deletions are final), which removes a recurring error in the system log. Developer ID build of the Mac app signed with Apple’s new G2 certificate authority.\n• 1.5.4: Two columns on iPad, Vision Pro and the open iPhone Duo: shares in the sidebar, folders on the right. With the iPhone Duo half open, the folders sit above the fold and a control deck below (profile, path, shares). The folder you are in stays the same when you open, close or fold the phone.\n• 1.5.3: The configuration synced with iCloud now survives a new iPhone or a reinstall from scratch: API key, Cloudflare service token and Unraid login are part of the profile and sync with it, so restored profiles work right away. Apple TV can take the configuration straight from iCloud.\n• 1.5.2: Fixes the Files app showing “Content unavailable” for Unraid Drive on iPhone and iPad, and adds “Rebuild the Files location” to each profile.\n• 1.5.1: Two devices can sync into the same Unraid folder without fighting — identical files are recognised by a quick checksum and skipped; new “This device wins” rule, also for Downloads sync; the Files extension no longer signs in at every request (session kept in the Keychain).\n• 1.5: Folder sync on the Mac — a folder of the Mac and a folder of Unraid kept aligned through the gateway (two-way or one-way, conflict and deletion policies, exclusions, continuous or scheduled).\n• Photos backup on Mac, iPhone, iPad and Vision Pro: originals into year/month folders, incremental, with an albums manifest; nothing is ever deleted on Unraid. Downloads sync on iPhone, iPad and Vision Pro.\n• The gateway keeps the registry of your syncs (unraid-gateway 0.14): per-user view with devices, syncs and files moved, and a switch to pause a sync from the server.\n• “Save to Unraid Drive” in the share sheet of every app: files, images, text and links to the folder you choose.\n• Handoff between your devices and “open where I left off”.\n• The Finder and Files show new files on the NAS within seconds.\n• Bug fixes and improvements.',
'it': '• 1.5.8: Le Impostazioni sono organizzate come quelle del sistema: su iPhone un elenco di argomenti (Profili, Generali, iCloud, Diagnostica, Informazioni app), ognuno con la sua pagina; su iPad, Vision Pro, Mac e iPhone Duo aperto due colonne, gli argomenti a sinistra e quello scelto a destra. Le spiegazioni sono dietro il pulsante (i) di ogni pagina.\n• 1.5.7: Le Informazioni di sistema mostrano la memoria davvero in uso (totale meno disponibile, come nella dashboard di Unraid): finora contavano anche la cache dei file e l’ARC di ZFS e sembrava quasi piena. Le etichette della dashboard del server (carico CPU, memoria, spazio usato) sono tradotte.\n• 1.5.6: La configurazione sincronizzata con iCloud ora è cifrata, con una password conservata nel Portachiavi iCloud (Impostazioni › iCloud › Password della configurazione); su ogni dispositivo le credenziali stanno nel Portachiavi. L’abbinamento con l’Apple TV usa un codice di 8 caratteri. Le azioni di Comandi Rapidi che leggono o scrivono file richiedono il dispositivo sbloccato.\n• 1.5.5: L’app File e il Finder non cercano più un cestino nelle posizioni di Unraid Drive (il NAS non ne ha: le eliminazioni sono definitive), e sparisce un errore ricorrente nel registro di sistema. La versione Developer ID dell’app Mac è firmata con la nuova autorità di certificazione G2 di Apple.\n• 1.5.4: Due colonne su iPad, Vision Pro e iPhone Duo aperto: share nella barra laterale, cartelle a destra. Con l’iPhone Duo aperto a metà, le cartelle stanno sopra la piega e sotto c’è un pannello di comandi (profilo, percorso, share). La cartella in cui sei resta la stessa quando apri, chiudi o pieghi il telefono.\n• 1.5.3: La configurazione sincronizzata con iCloud ora sopravvive a un nuovo iPhone o a una reinstallazione da zero: API key, service token Cloudflare e accesso Unraid fanno parte del profilo e si sincronizzano con lui, così i profili ripristinati funzionano subito. Apple TV può prendere la configurazione direttamente da iCloud.\n• 1.5.2: Risolto il problema dell’app File che mostrava «Contenuto non disponibile» per Unraid Drive su iPhone e iPad; nuovo «Ricostruisci la posizione File» in ogni profilo.\n• 1.5.1: Due dispositivi possono sincronizzare la stessa cartella di Unraid senza conflitti — i file identici sono riconosciuti da un checksum rapido e saltati; nuova regola «Vince questo dispositivo», anche per Download; l’estensione File non accede più al gateway a ogni richiesta (sessione conservata nel portachiavi).\n• 1.5: Sincronizzazione delle cartelle sul Mac — una cartella del Mac e una cartella di Unraid allineate tramite il gateway (bidirezionale o a senso unico, politiche per conflitti ed eliminazioni, esclusioni, continua o pianificata).\n• Backup delle Foto su Mac, iPhone, iPad e Vision Pro: originali in cartelle anno/mese, incrementale, con l’elenco degli album; su Unraid non si cancella mai nulla. Sincronizzazione di Download su iPhone, iPad e Vision Pro.\n• Il gateway tiene il registro delle sincronizzazioni (unraid-gateway 0.14): vista per utente con dispositivi, sincronizzazioni e file movimentati, e un interruttore per mettere in pausa una sincronizzazione dal server.\n• «Salva in Unraid Drive» nel foglio di condivisione di ogni app: file, immagini, testo e link nella cartella che scegli.\n• Handoff fra i tuoi dispositivi e «apri dove ero rimasto».\n• Finder e File mostrano i nuovi file sul NAS in pochi secondi.\n• Correzioni di bug e miglioramenti.',
'es-ES': '• 1.5.8: Los Ajustes se organizan como los del sistema: en el iPhone una lista de temas (Perfiles, General, iCloud, Diagnóstico, Información de la app), cada uno con su página; en iPad, Vision Pro, Mac y el iPhone Duo abierto dos columnas, los temas a la izquierda y el elegido a la derecha. Las explicaciones están tras el botón (i) de cada página.\n• 1.5.7: La información del sistema muestra la memoria realmente en uso (total menos disponible, como en el panel de Unraid): hasta ahora contaba también la caché de archivos y el ARC de ZFS y parecía casi llena. Las etiquetas del panel del servidor (carga de CPU, memoria, espacio usado) están traducidas.\n• 1.5.6: La configuración sincronizada con iCloud ahora está cifrada, con una contraseña guardada en el Llavero de iCloud (Ajustes › iCloud › Contraseña de la configuración); en cada dispositivo las credenciales están en el Llavero. El enlace con el Apple TV usa un código de 8 caracteres. Las acciones de Atajos que leen o escriben archivos requieren el dispositivo desbloqueado.\n• 1.5.5: La app Archivos y el Finder ya no buscan una papelera en las ubicaciones de Unraid Drive (el NAS no tiene: los borrados son definitivos), lo que elimina un error recurrente en el registro del sistema. La versión Developer ID de la app para Mac está firmada con la nueva autoridad de certificación G2 de Apple.\n• 1.5.4: Dos columnas en iPad, Vision Pro y el iPhone Duo abierto: recursos compartidos en la barra lateral, carpetas a la derecha. Con el iPhone Duo medio abierto, las carpetas quedan sobre el pliegue y debajo hay un panel de controles (perfil, ruta, recursos). La carpeta en la que estás se mantiene al abrir, cerrar o plegar el teléfono.\n• 1.5.3: La configuración sincronizada con iCloud ahora sobrevive a un iPhone nuevo o a una reinstalación desde cero: la clave API, el token de servicio de Cloudflare y el acceso a Unraid forman parte del perfil y se sincronizan con él, así que los perfiles restaurados funcionan al instante. El Apple TV puede tomar la configuración directamente de iCloud.\n• 1.5.2: Corregido el problema de la app Archivos que mostraba «Contenido no disponible» para Unraid Drive en iPhone y iPad; nuevo «Reconstruir la ubicación en Archivos» en cada perfil.\n• 1.5.1: Dos dispositivos pueden sincronizar la misma carpeta de Unraid sin conflictos: los archivos idénticos se reconocen con una suma de verificación rápida y se omiten; nueva regla «Gana este dispositivo», también para Descargas; la extensión de Archivos ya no inicia sesión en cada petición (sesión guardada en el llavero).\n• 1.5: Sincronización de carpetas en el Mac — una carpeta del Mac y una de Unraid alineadas a través del gateway (bidireccional o unidireccional, políticas de conflictos y borrados, exclusiones, continua o programada).\n• Copia de Fotos en Mac, iPhone, iPad y Vision Pro: originales en carpetas año/mes, incremental, con la lista de álbumes; en Unraid nunca se borra nada. Sincronización de Descargas en iPhone, iPad y Vision Pro.\n• El gateway guarda el registro de tus sincronizaciones (unraid-gateway 0.14): vista por usuario con dispositivos, sincronizaciones y archivos movidos, y un interruptor para pausarlas desde el servidor.\n• «Guardar en Unraid Drive» en la hoja de compartir de cualquier app: archivos, imágenes, texto y enlaces a la carpeta que elijas.\n• Handoff entre tus dispositivos y «abrir donde lo dejé».\n• Finder y Archivos muestran los archivos nuevos del NAS en segundos.\n• Corrección de errores y mejoras.',
'fr-FR': '• 1.5.8 : Les Réglages sont organisés comme ceux du système : sur iPhone une liste de rubriques (Profils, Général, iCloud, Diagnostic, Infos de l’app), chacune avec sa page ; sur iPad, Vision Pro, Mac et l’iPhone Duo ouvert deux colonnes, les rubriques à gauche et celle choisie à droite. Les explications sont derrière le bouton (i) de chaque page.\n• 1.5.7 : Les informations système affichent la mémoire réellement utilisée (total moins disponible, comme dans le tableau de bord Unraid) : jusqu’ici elles comptaient aussi le cache des fichiers et l’ARC de ZFS et semblaient presque pleines. Les libellés du tableau de bord du serveur (charge CPU, mémoire, espace utilisé) sont traduits.\n• 1.5.6 : La configuration synchronisée avec iCloud est désormais chiffrée, avec un mot de passe conservé dans le trousseau iCloud (Réglages › iCloud › Mot de passe de la configuration) ; sur chaque appareil, les identifiants sont dans le trousseau. L’association avec l’Apple TV utilise un code de 8 caractères. Les actions Raccourcis qui lisent ou écrivent des fichiers demandent un appareil déverrouillé.\n• 1.5.5 : L’app Fichiers et le Finder ne cherchent plus de corbeille dans les emplacements Unraid Drive (le NAS n’en a pas : les suppressions sont définitives), ce qui supprime une erreur récurrente dans le journal système. La version Developer ID de l’app Mac est signée avec la nouvelle autorité de certification G2 d’Apple.\n• 1.5.4 : Deux colonnes sur iPad, Vision Pro et l’iPhone Duo ouvert : partages dans la barre latérale, dossiers à droite. Avec l’iPhone Duo à moitié ouvert, les dossiers sont au-dessus du pli et un panneau de commandes en dessous (profil, chemin, partages). Le dossier où vous êtes reste le même quand vous ouvrez, fermez ou pliez le téléphone.\n• 1.5.3 : La configuration synchronisée avec iCloud survit désormais à un nouvel iPhone ou à une réinstallation complète : clé API, jeton de service Cloudflare et identifiants Unraid font partie du profil et se synchronisent avec lui, les profils restaurés fonctionnent donc tout de suite. L’Apple TV peut récupérer la configuration directement depuis iCloud.\n• 1.5.2 : Corrige l’app Fichiers qui affichait « Contenu indisponible » pour Unraid Drive sur iPhone et iPad ; nouveau « Reconstruire l’emplacement dans Fichiers » dans chaque profil.\n• 1.5.1 : Deux appareils peuvent synchroniser le même dossier Unraid sans conflit : les fichiers identiques sont reconnus par une somme de contrôle rapide et ignorés ; nouvelle règle « Cet appareil gagne », aussi pour Téléchargements ; l’extension Fichiers ne se reconnecte plus à chaque requête (session conservée dans le trousseau).\n• 1.5 : Synchronisation de dossiers sur le Mac — un dossier du Mac et un dossier d’Unraid alignés via la passerelle (bidirectionnelle ou à sens unique, politiques de conflits et de suppressions, exclusions, continue ou planifiée).\n• Sauvegarde Photos sur Mac, iPhone, iPad et Vision Pro : originaux dans des dossiers année/mois, incrémentale, avec la liste des albums ; rien n’est jamais supprimé sur Unraid. Synchronisation des Téléchargements sur iPhone, iPad et Vision Pro.\n• La passerelle tient le registre de vos synchronisations (unraid-gateway 0.14) : vue par utilisateur avec appareils, synchronisations et fichiers transférés, et un interrupteur pour suspendre une synchronisation depuis le serveur.\n• « Enregistrer dans Unraid Drive » dans la feuille de partage de toute app : fichiers, images, texte et liens vers le dossier choisi.\n• Handoff entre vos appareils et « ouvrir là où j’en étais ».\n• Le Finder et Fichiers affichent les nouveaux fichiers du NAS en quelques secondes.\n• Corrections de bugs et améliorations.',
'de-DE': '• 1.5.8: Die Einstellungen sind wie die des Systems aufgebaut: auf dem iPhone eine Liste von Themen (Profile, Allgemein, iCloud, Diagnose, App-Info), jedes mit eigener Seite; auf iPad, Vision Pro, Mac und dem geöffneten iPhone Duo zwei Spalten, links die Themen, rechts das gewählte. Erklärungen stehen hinter der (i)-Taste jeder Seite.\n• 1.5.7: Die Systeminformationen zeigen den wirklich belegten Arbeitsspeicher (gesamt minus verfügbar, wie im Unraid-Dashboard): bisher zählten Dateicache und ZFS-ARC mit, der Speicher wirkte fast voll. Die Beschriftungen des Server-Dashboards (CPU-Last, Arbeitsspeicher, belegter Platz) sind übersetzt.\n• 1.5.6: Die mit iCloud synchronisierte Konfiguration ist jetzt verschlüsselt, mit einem Passwort im iCloud-Schlüsselbund (Einstellungen › iCloud › Konfigurationspasswort); auf jedem Gerät liegen die Zugangsdaten im Schlüsselbund. Das Koppeln mit dem Apple TV nutzt einen 8-stelligen Code. Kurzbefehle, die Dateien lesen oder schreiben, brauchen ein entsperrtes Gerät.\n• 1.5.5: Die Dateien-App und der Finder suchen in Unraid-Drive-Speicherorten keinen Papierkorb mehr (das NAS hat keinen: Löschen ist endgültig); damit verschwindet ein wiederkehrender Fehler im Systemprotokoll. Die Developer-ID-Version der Mac-App ist mit Apples neuer G2-Zertifizierungsstelle signiert.\n• 1.5.4: Zwei Spalten auf iPad, Vision Pro und dem geöffneten iPhone Duo: Freigaben in der Seitenleiste, Ordner rechts. Mit dem halb geöffneten iPhone Duo liegen die Ordner über dem Falz und darunter ein Bedienfeld (Profil, Pfad, Freigaben). Der aktuelle Ordner bleibt erhalten, wenn du das Telefon öffnest, schließt oder faltest.\n• 1.5.3: Die mit iCloud synchronisierte Konfiguration übersteht jetzt ein neues iPhone oder eine komplette Neuinstallation: API-Schlüssel, Cloudflare-Service-Token und Unraid-Anmeldung gehören zum Profil und werden mit ihm synchronisiert, wiederhergestellte Profile funktionieren sofort. Apple TV kann die Konfiguration direkt aus iCloud übernehmen.\n• 1.5.2: Behebt, dass die Dateien-App für Unraid Drive auf iPhone und iPad „Inhalt nicht verfügbar“ zeigte; neu: „Dateien-Speicherort neu aufbauen“ in jedem Profil.\n• 1.5.1: Zwei Geräte können denselben Unraid-Ordner ohne Konflikte synchronisieren – identische Dateien werden per schneller Prüfsumme erkannt und übersprungen; neue Regel „Dieses Gerät gewinnt“, auch für Downloads; die Dateien-Erweiterung meldet sich nicht mehr bei jeder Anfrage an (Sitzung im Schlüsselbund).\n• 1.5: Ordner-Synchronisierung auf dem Mac — ein Ordner des Mac und ein Unraid-Ordner über das Gateway abgeglichen (beidseitig oder einseitig, Konflikt- und Löschregeln, Ausschlüsse, fortlaufend oder geplant).\n• Fotos-Backup auf Mac, iPhone, iPad und Vision Pro: Originale in Jahr/Monat-Ordner, inkrementell, mit Albenliste; auf Unraid wird nie etwas gelöscht. Downloads-Synchronisierung auf iPhone, iPad und Vision Pro.\n• Das Gateway führt das Register deiner Synchronisierungen (unraid-gateway 0.14): Ansicht pro Benutzer mit Geräten, Synchronisierungen und übertragenen Dateien und einem Schalter, um eine Synchronisierung vom Server aus zu pausieren.\n• „In Unraid Drive sichern“ im Teilen-Menü jeder App: Dateien, Bilder, Text und Links in den gewählten Ordner.\n• Handoff zwischen deinen Geräten und „dort öffnen, wo ich aufgehört habe“.\n• Finder und Dateien zeigen neue Dateien auf dem NAS innerhalb von Sekunden.\n• Fehlerbehebungen und Verbesserungen.',
'zh-Hans': '• 1.5.8：设置的布局与系统设置相同：在 iPhone 上是主题列表（配置文件、通用、iCloud、诊断、应用信息），每个主题打开各自的页面；在 iPad、Vision Pro、Mac 和展开的 iPhone Duo 上为双栏，左侧为主题，右侧为所选内容。说明位于每页的 (i) 按钮后。\n• 1.5.7：系统信息显示真正使用的内存（总量减去可用量，与 Unraid 仪表板一致）：此前还计入了文件缓存和 ZFS ARC，看起来几乎已满。服务器仪表板的标签（CPU 负载、内存、已用空间）现已翻译。\n• 1.5.6：通过 iCloud 同步的配置现已加密，其密码保存在 iCloud 钥匙串中（设置 › iCloud › 配置密码）；每台设备上的凭据保存在钥匙串中。与 Apple TV 配对使用 8 位字符代码。读取或写入文件的快捷指令操作需要设备处于解锁状态。\n• 1.5.5：“文件” App 和访达不再在 Unraid Drive 位置中查找废纸篓（NAS 没有废纸篓：删除即永久），系统日志中反复出现的错误随之消失。Mac App 的 Developer ID 版本使用 Apple 新的 G2 证书颁发机构签名。\n• 1.5.4：iPad、Vision Pro 和展开的 iPhone Duo 上采用双栏：边栏显示共享，右侧显示文件夹。iPhone Duo 半开时，文件夹位于折痕上方，下方是控制面板（配置文件、路径、共享）。打开、合上或折叠手机时，当前文件夹保持不变。\n• 1.5.3：通过 iCloud 同步的配置现在在新 iPhone 或全新重装后依然完整：API 密钥、Cloudflare 服务令牌和 Unraid 登录信息成为配置文件的一部分并随之同步，恢复的配置文件可立即使用。Apple TV 可直接从 iCloud 获取配置。\n• 1.5.2：修复 iPhone 和 iPad 上“文件” App 对 Unraid Drive 显示“内容不可用”的问题；每个配置文件新增“重建‘文件’位置”。\n• 1.5.1：两台设备可同步到同一个 Unraid 文件夹而不冲突——相同文件通过快速校验和识别并跳过；新增“此设备优先”规则，也适用于下载同步；“文件”扩展不再每次请求都登录（会话保存在钥匙串）。\n• 1.5：Mac 上的文件夹同步——通过网关使 Mac 的文件夹与 Unraid 的文件夹保持一致（双向或单向，冲突与删除策略，排除规则，持续或定时）。\n• Mac、iPhone、iPad 和 Vision Pro 上的照片备份：原件按年/月文件夹增量备份，并附相簿清单；Unraid 上的内容永不删除。iPhone、iPad 和 Vision Pro 上的下载同步。\n• 网关保存同步注册表（unraid-gateway 0.14）：按用户查看设备、同步和传输的文件，并可从服务器端暂停同步。\n• 任何 App 的共享菜单中的“存储到 Unraid Drive”：文件、图片、文本和链接保存到所选文件夹。\n• 设备间的接力以及“打开我离开的位置”。\n• 访达和“文件”可在数秒内显示 NAS 上的新文件。\n• 修复错误并改进。',
'ar-SA': '• 1.5.8: أصبحت الإعدادات منظمة مثل إعدادات النظام: على iPhone قائمة مواضيع (الملفات الشخصية، عام، iCloud، التشخيص، معلومات التطبيق) لكل منها صفحتها؛ وعلى iPad وVision Pro وMac وiPhone Duo المفتوح عمودان، المواضيع على اليسار والموضوع المختار على اليمين. الشروح خلف زر (i) في كل صفحة.\n• 1.5.7: تعرض معلومات النظام الذاكرة المستخدمة فعلًا (الإجمالي ناقص المتاح، كما في لوحة Unraid): كانت تحتسب سابقًا ذاكرة التخزين المؤقت للملفات وARC الخاصة بـ ZFS فتبدو شبه ممتلئة. وأصبحت تسميات لوحة الخادم (حمل المعالج، الذاكرة، المساحة المستخدمة) مترجمة.\n• 1.5.6: أصبحت الإعدادات المتزامنة عبر iCloud مشفرة بكلمة سر محفوظة في سلسلة مفاتيح iCloud (الإعدادات › iCloud › كلمة سر الإعدادات)؛ وتُحفظ بيانات الاعتماد في سلسلة المفاتيح على كل جهاز. يستخدم إقران Apple TV رمزًا من 8 أحرف. تتطلب إجراءات الاختصارات التي تقرأ الملفات أو تكتبها جهازًا غير مقفل.\n• 1.5.5: لم يعد تطبيق الملفات وFinder يبحثان عن سلة مهملات في مواقع Unraid Drive (لا يملك NAS سلة: الحذف نهائي)، فيختفي خطأ متكرر في سجل النظام. نسخة Developer ID من تطبيق Mac موقّعة بسلطة الشهادات G2 الجديدة من Apple.\n• 1.5.4: عمودان على iPad وVision Pro وiPhone Duo المفتوح: المشاركات في الشريط الجانبي والمجلدات على اليمين. عند فتح iPhone Duo إلى النصف تكون المجلدات فوق الطيّة ولوحة تحكم أسفلها (الملف الشخصي، المسار، المشاركات). يبقى المجلد الذي أنت فيه كما هو عند فتح الهاتف أو إغلاقه أو طيّه.\n• 1.5.3: أصبحت الإعدادات المتزامنة مع iCloud تصمد أمام iPhone جديد أو إعادة تثبيت من الصفر: مفتاح API ورمز خدمة Cloudflare وتسجيل دخول Unraid جزء من الملف الشخصي ويُزامَن معه، فتعمل الملفات المستعادة فورًا. يمكن لـ Apple TV أخذ الإعدادات مباشرة من iCloud.\n• 1.5.2: إصلاح ظهور «المحتوى غير متاح» لـ Unraid Drive في تطبيق الملفات على iPhone وiPad، وإضافة «إعادة بناء موقع الملفات» في كل ملف شخصي.\n• 1.5.1: يمكن لجهازين المزامنة إلى مجلد Unraid نفسه دون تعارض — تُعرف الملفات المتطابقة بمجموع تحقق سريع وتُتخطى؛ قاعدة جديدة «هذا الجهاز يفوز» للتنزيلات أيضًا؛ لم يعد امتداد الملفات يسجّل الدخول عند كل طلب (الجلسة محفوظة في سلسلة المفاتيح).\n• 1.5: مزامنة المجلدات على Mac — مجلد على Mac ومجلد على Unraid متطابقان عبر البوابة (ثنائية أو أحادية الاتجاه، سياسات التعارض والحذف، الاستثناءات، مستمرة أو مجدولة).\n• النسخ الاحتياطي للصور على Mac وiPhone وiPad وVision Pro: الأصول في مجلدات سنة/شهر، تزايديًا، مع قائمة الألبومات؛ لا يُحذف شيء على Unraid أبدًا. مزامنة التنزيلات على iPhone وiPad وVision Pro.\n• تحتفظ البوابة بسجل مزامناتك (unraid-gateway 0.14): عرض لكل مستخدم مع الأجهزة والمزامنات والملفات المنقولة، ومفتاح لإيقاف مزامنة مؤقتًا من الخادم.\n• «حفظ في Unraid Drive» في قائمة المشاركة لأي تطبيق: ملفات وصور ونصوص وروابط إلى المجلد الذي تختاره.\n• Handoff بين أجهزتك و«فتح حيث توقفت».\n• يعرض Finder و«الملفات» الملفات الجديدة على NAS خلال ثوانٍ.\n• إصلاحات للأخطاء وتحسينات.',
}
for l, t in list(WHATS_NEW.items()) + list(RELEASE_NOTES.items()):
    assert len(t) <= 4000, (l, "whatsNew", len(t))
assert WHATS_NEW.keys() == RELEASE_NOTES.keys()

# Paragraph appended to the tvOS listing (App Store Connect platform TV_OS), per locale.
TV_PARAGRAPH = {
"en-US": "ON APPLE TV\nThe same app on Apple TV (tvOS 17+): browse your shares and play photos, music and video straight from the NAS through unraid-gateway, with your Unraid user's permissions. Apple formats use the system player; MKV, AVI, WebM, FLAC and the rest play in the built-in open-source mpv player. Pair the TV with an 8-character code from your iPhone, iPad or Mac: nothing to type on the remote.",
"it": "SU APPLE TV\nLa stessa app su Apple TV (tvOS 17+): sfoglia le share e riproduci foto, musica e video direttamente dal NAS tramite unraid-gateway, con i permessi del tuo utente Unraid. I formati Apple usano il lettore di sistema; MKV, AVI, WebM, FLAC e gli altri si riproducono con il lettore mpv open source integrato. Abbina la TV con un codice di 8 caratteri da iPhone, iPad o Mac: niente da digitare sul telecomando.",
"es-ES": "EN EL APPLE TV\nLa misma app en Apple TV (tvOS 17+): explora tus recursos compartidos y reproduce fotos, música y vídeo directamente desde el NAS a través de unraid-gateway, con los permisos de tu usuario Unraid. Los formatos Apple usan el reproductor del sistema; MKV, AVI, WebM, FLAC y el resto se reproducen con el reproductor mpv de código abierto integrado. Empareja el TV con un código de 8 caracteres desde tu iPhone, iPad o Mac: nada que escribir en el mando.",
"fr-FR": "SUR APPLE TV\nLa même app sur Apple TV (tvOS 17+) : parcourez vos partages et lisez photos, musique et vidéos directement depuis le NAS via unraid-gateway, avec les permissions de votre utilisateur Unraid. Les formats Apple utilisent le lecteur système ; MKV, AVI, WebM, FLAC et les autres sont lus par le lecteur mpv open source intégré. Jumelez la TV avec un code de 8 caractères depuis votre iPhone, iPad ou Mac : rien à saisir sur la télécommande.",
"de-DE": "AUF APPLE TV\nDieselbe App auf Apple TV (tvOS 17+): Freigaben durchsuchen und Fotos, Musik und Videos direkt vom NAS über unraid-gateway wiedergeben, mit den Berechtigungen deines Unraid-Benutzers. Apple-Formate nutzen den Systemplayer; MKV, AVI, WebM, FLAC und der Rest laufen im integrierten Open-Source-Player mpv. Kopple den TV mit einem 8-stelligen Code von iPhone, iPad oder Mac: nichts auf der Fernbedienung zu tippen.",
"zh-Hans": "在 Apple TV 上\n同一个应用登陆 Apple TV（tvOS 17+）：浏览共享并通过 unraid-gateway 以你的 Unraid 用户权限直接播放 NAS 上的照片、音乐和视频。Apple 格式使用系统播放器；MKV、AVI、WebM、FLAC 等则由内置的开源 mpv 播放器播放。用 iPhone、iPad 或 Mac 上的 8 位字符代码配对电视，遥控器上无需输入任何内容。",
"ar-SA": "على Apple TV\nالتطبيق نفسه على Apple TV (tvOS 17+): استعرض مشاركاتك وشغّل الصور والموسيقى والفيديو مباشرة من NAS عبر unraid-gateway بصلاحيات مستخدم Unraid الخاص بك. صيغ Apple تستخدم مشغّل النظام؛ أما MKV وAVI وWebM وFLAC وغيرها فتُشغَّل بمشغّل mpv مفتوح المصدر المدمج. اقرن التلفاز برمز من 8 أحرف من iPhone أو iPad أو Mac: لا شيء تكتبه على جهاز التحكم.",
}

# Privacy policy text (App Store Connect → App Information → Privacy Policy Text). Required for tvOS,
# where the App Store has no browser to open the privacy policy URL. Mirrors PRIVACY.md / docs/index.html.
PRIVACY_TEXT = {
"en-US": "Unraid Drive connects to YOUR OWN Unraid server through the unraid-gateway service you run yourself. The developer operates no server and receives no data from the app.\n\nDATA THE APP PROCESSES\n• Gateway URL, Unraid API key, optional Unraid username/password and Cloudflare Access token: entered by you, stored on the device as part of the server profile (shared only with the app’s own extensions), sent only to the gateway URL you entered. With “Sync configuration with iCloud” on (Settings › iCloud; on by default, you can turn it off), the profiles, credentials included, are stored in your own iCloud Key-Value Storage, provided and encrypted by Apple, so your other devices and a reinstall get them; the readable servers.json in iCloud Drive never contains credentials.\n• Your files: transferred directly between your device and your gateway; files you open are cached on the device like with any cloud provider and can be removed at any time.\n• Server information shown in the dashboard is read from your Unraid API through your gateway and not stored beyond the app cache.\n• Apple TV: pairing uses a one-time 6-digit code; the server configuration is encrypted with that code and exchanged through your own iCloud account only.\n\nDATA THE APP DOES NOT COLLECT\nNo analytics, no advertising, no crash reporting, no account system. The demo server is a simulation that lives entirely on your device.\n\nYOUR CHOICES\nRemove a server to delete its profile, credentials and locations; “Remove the copy from iCloud” in Settings › iCloud deletes the iCloud copy; uninstall the app to remove everything.\n\nCONTACT\ngithub.com/sidimam/unraid-drive/issues — Full policy: sidimam.github.io/unraid-drive",
"it": "Unraid Drive si collega al TUO server Unraid tramite il servizio unraid-gateway che gestisci tu. Lo sviluppatore non gestisce alcun server e non riceve dati dall’app.\n\nDATI TRATTATI DALL’APP\n• URL del gateway, API key di Unraid, utente/password Unraid e token Cloudflare Access facoltativi: inseriti da te, salvati sul dispositivo nel profilo del server (condiviso solo con le estensioni dell’app), inviati solo all’URL del gateway che hai indicato. Con “Sincronizza configurazione con iCloud” attivo (Impostazioni › iCloud; attivo per impostazione predefinita, puoi disattivarlo) i profili, credenziali comprese, sono salvati nel tuo archivio chiave-valore di iCloud, fornito e cifrato da Apple, così gli altri tuoi dispositivi e una reinstallazione li ritrovano; il servers.json leggibile in iCloud Drive non contiene mai credenziali.\n• I tuoi file: trasferiti direttamente tra il dispositivo e il tuo gateway; i file aperti sono memorizzati nella cache del dispositivo come con qualsiasi provider cloud e possono essere rimossi in ogni momento.\n• Le informazioni sul server mostrate nella dashboard sono lette dall’API di Unraid tramite il gateway e non conservate oltre la cache dell’app.\n• Apple TV: l’abbinamento usa un codice monouso di 6 cifre; la configurazione del server è cifrata con quel codice e scambiata solo tramite il tuo account iCloud.\n\nDATI CHE L’APP NON RACCOGLIE\nNessuna analisi, nessuna pubblicità, nessun servizio di crash report, nessun account. Il server demo è una simulazione che vive interamente sul dispositivo.\n\nLE TUE SCELTE\nRimuovi un server per cancellarne profilo, credenziali e posizioni; “Rimuovi la copia da iCloud” in Impostazioni › iCloud cancella la copia su iCloud; disinstalla l’app per rimuovere tutto.\n\nCONTATTI\ngithub.com/sidimam/unraid-drive/issues — Informativa completa: sidimam.github.io/unraid-drive",
"es-ES": "Unraid Drive se conecta a TU PROPIO servidor Unraid mediante el servicio unraid-gateway que ejecutas tú. El desarrollador no opera ningún servidor ni recibe datos de la app.\n\nDATOS QUE PROCESA LA APP\n• URL del gateway, clave API de Unraid, usuario/contraseña de Unraid y token de Cloudflare Access opcionales: los introduces tú, se guardan en el dispositivo dentro del perfil del servidor (compartido solo con las extensiones de la app) y se envían solo a la URL del gateway que indicaste. Con “Sincronizar configuración con iCloud” activado (Ajustes › iCloud; activado por defecto, puedes desactivarlo), los perfiles, credenciales incluidas, se guardan en tu propio almacenamiento clave-valor de iCloud, proporcionado y cifrado por Apple, para que tus otros dispositivos y una reinstalación los recuperen; el servers.json legible de iCloud Drive nunca contiene credenciales.\n• Tus archivos: se transfieren directamente entre el dispositivo y tu gateway; los archivos abiertos se almacenan en la caché del dispositivo como con cualquier proveedor en la nube y pueden eliminarse en cualquier momento.\n• La información del servidor mostrada en el panel se lee de tu API de Unraid a través del gateway y no se conserva más allá de la caché de la app.\n• Apple TV: el emparejamiento usa un código de 6 cifras de un solo uso; la configuración del servidor se cifra con ese código y se intercambia únicamente a través de tu cuenta de iCloud.\n\nDATOS QUE LA APP NO RECOPILA\nSin analíticas, sin publicidad, sin informes de fallos, sin sistema de cuentas. El servidor de demostración es una simulación que vive por completo en tu dispositivo.\n\nTUS OPCIONES\nElimina un servidor para borrar su perfil, credenciales y ubicaciones; “Eliminar la copia de iCloud” en Ajustes › iCloud borra la copia de iCloud; desinstala la app para eliminar todo.\n\nCONTACTO\ngithub.com/sidimam/unraid-drive/issues — Política completa: sidimam.github.io/unraid-drive",
"fr-FR": "Unraid Drive se connecte à VOTRE PROPRE serveur Unraid via le service unraid-gateway que vous exploitez vous-même. Le développeur n’exploite aucun serveur et ne reçoit aucune donnée de l’app.\n\nDONNÉES TRAITÉES PAR L’APP\n• URL de la passerelle, clé API Unraid, identifiant/mot de passe Unraid et jeton Cloudflare Access facultatifs : saisis par vous, stockés sur l’appareil dans le profil du serveur (partagé uniquement avec les extensions de l’app), envoyés uniquement à l’URL de passerelle indiquée. Avec « Synchroniser la configuration avec iCloud » activé (Réglages › iCloud ; activé par défaut, vous pouvez le désactiver), les profils, identifiants compris, sont stockés dans votre propre stockage clé-valeur iCloud, fourni et chiffré par Apple, afin que vos autres appareils et une réinstallation les retrouvent ; le servers.json lisible dans iCloud Drive ne contient jamais d’identifiants.\n• Vos fichiers : transférés directement entre votre appareil et votre passerelle ; les fichiers ouverts sont mis en cache sur l’appareil comme avec tout fournisseur cloud et peuvent être supprimés à tout moment.\n• Les informations serveur affichées dans le tableau de bord sont lues depuis votre API Unraid via la passerelle et ne sont pas conservées au-delà du cache de l’app.\n• Apple TV : le jumelage utilise un code à 6 chiffres à usage unique ; la configuration du serveur est chiffrée avec ce code et échangée uniquement via votre propre compte iCloud.\n\nDONNÉES QUE L’APP NE COLLECTE PAS\nAucune analyse, aucune publicité, aucun rapport de plantage, aucun système de compte. Le serveur de démonstration est une simulation qui vit entièrement sur votre appareil.\n\nVOS CHOIX\nSupprimez un serveur pour effacer son profil, ses identifiants et ses emplacements ; « Supprimer la copie d’iCloud » dans Réglages › iCloud efface la copie iCloud ; désinstallez l’app pour tout supprimer.\n\nCONTACT\ngithub.com/sidimam/unraid-drive/issues — Politique complète : sidimam.github.io/unraid-drive",
"de-DE": "Unraid Drive verbindet sich mit DEINEM EIGENEN Unraid-Server über den unraid-gateway-Dienst, den du selbst betreibst. Der Entwickler betreibt keinen Server und erhält keine Daten aus der App.\n\nVON DER APP VERARBEITETE DATEN\n• Gateway-URL, Unraid-API-Schlüssel, optional Unraid-Benutzername/Passwort und Cloudflare-Access-Token: von dir eingegeben, auf dem Gerät im Serverprofil gespeichert (nur mit den Erweiterungen der App geteilt), nur an die von dir angegebene Gateway-URL gesendet. Mit „Konfiguration mit iCloud synchronisieren“ (Einstellungen › iCloud; standardmäßig an, abschaltbar) werden die Profile samt Zugangsdaten in deinem eigenen iCloud-Key-Value-Speicher abgelegt, bereitgestellt und verschlüsselt von Apple, damit deine anderen Geräte und eine Neuinstallation sie erhalten; die lesbare servers.json in iCloud Drive enthält nie Zugangsdaten.\n• Deine Dateien: werden direkt zwischen deinem Gerät und deinem Gateway übertragen; geöffnete Dateien werden wie bei jedem Cloud-Anbieter auf dem Gerät zwischengespeichert und können jederzeit entfernt werden.\n• Serverinformationen im Dashboard werden über das Gateway aus deiner Unraid-API gelesen und nicht über den App-Cache hinaus gespeichert.\n• Apple TV: Die Kopplung verwendet einen einmaligen 6-stelligen Code; die Serverkonfiguration wird mit diesem Code verschlüsselt und ausschließlich über dein eigenes iCloud-Konto ausgetauscht.\n\nDATEN, DIE DIE APP NICHT ERHEBT\nKeine Analysen, keine Werbung, keine Absturzberichte, kein Kontosystem. Der Demo-Server ist eine Simulation, die vollständig auf deinem Gerät läuft.\n\nDEINE WAHL\nEntferne einen Server, um Profil, Zugangsdaten und Orte zu löschen; „Kopie aus iCloud entfernen“ unter Einstellungen › iCloud löscht die iCloud-Kopie; deinstalliere die App, um alles zu entfernen.\n\nKONTAKT\ngithub.com/sidimam/unraid-drive/issues — Vollständige Richtlinie: sidimam.github.io/unraid-drive",
"zh-Hans": "Unraid Drive 通过你自己运行的 unraid-gateway 服务连接到你自己的 Unraid 服务器。开发者不运营任何服务器，也不会从应用接收任何数据。\n\n应用处理的数据\n• 网关地址、Unraid API 密钥、可选的 Unraid 用户名/密码和 Cloudflare Access 令牌：由你输入，作为服务器配置文件的一部分保存在设备上（仅与本应用的扩展共享），只发送到你填写的网关地址。开启“通过 iCloud 同步配置”（设置 › iCloud；默认开启，可关闭）后，配置文件连同凭据保存在你自己的 iCloud 键值存储中，由 Apple 提供并加密，你的其他设备以及重新安装后都能取回；iCloud 云盘中可读的 servers.json 从不包含凭据。\n• 你的文件：直接在设备与你的网关之间传输；打开过的文件会像任何云服务一样缓存在设备上，可随时删除。\n• 仪表板中显示的服务器信息通过网关从你的 Unraid API 读取，不会在应用缓存之外保存。\n• Apple TV：配对使用一次性 6 位代码；服务器配置用该代码加密，仅通过你自己的 iCloud 账户交换。\n\n应用不会收集的数据\n没有分析、没有广告、没有崩溃报告、没有账户系统。演示服务器是完全运行在设备上的模拟。\n\n你的选择\n移除服务器即可删除其配置文件、凭据和位置；“设置 › iCloud”中的“从 iCloud 移除副本”会删除 iCloud 副本；卸载应用即可删除全部数据。\n\n联系方式\ngithub.com/sidimam/unraid-drive/issues — 完整政策：sidimam.github.io/unraid-drive",
"ar-SA": "يتصل Unraid Drive بخادم Unraid الخاص بك عبر خدمة unraid-gateway التي تشغّلها أنت. لا يشغّل المطوّر أي خادم ولا يتلقى أي بيانات من التطبيق.\n\nالبيانات التي يعالجها التطبيق\n• عنوان البوابة، مفتاح Unraid API، واسم مستخدم/كلمة مرور Unraid ورمز Cloudflare Access الاختياريان: تُدخلها أنت، وتُحفظ على الجهاز ضمن الملف الشخصي للخادم (مشترك فقط مع امتدادات التطبيق)، وتُرسل فقط إلى عنوان البوابة الذي أدخلته. عند تفعيل «مزامنة الإعدادات مع iCloud» (الإعدادات › iCloud؛ مفعّلة افتراضيًا ويمكنك إيقافها)، تُحفظ الملفات الشخصية مع بيانات اعتمادها في مخزن القيم الخاص بك في iCloud، الذي توفره Apple وتشفّره، لتحصل عليها أجهزتك الأخرى وأي إعادة تثبيت؛ ملف servers.json المقروء في iCloud Drive لا يحتوي أبدًا على بيانات اعتماد.\n• ملفاتك: تُنقل مباشرة بين جهازك وبوابتك؛ الملفات التي تفتحها تُخزَّن مؤقتًا على الجهاز كما هو الحال مع أي مزود سحابي ويمكن حذفها في أي وقت.\n• معلومات الخادم المعروضة في لوحة المعلومات تُقرأ من Unraid API عبر بوابتك ولا تُحفظ خارج ذاكرة التطبيق المؤقتة.\n• Apple TV: يستخدم الاقتران رمزًا من 6 أرقام لمرة واحدة؛ تُشفَّر إعدادات الخادم بهذا الرمز وتُتبادل فقط عبر حساب iCloud الخاص بك.\n\nالبيانات التي لا يجمعها التطبيق\nلا تحليلات ولا إعلانات ولا تقارير أعطال ولا نظام حسابات. الخادم التجريبي محاكاة تعمل بالكامل على جهازك.\n\nخياراتك\nأزل خادمًا لحذف ملفه الشخصي وبيانات اعتماده ومواقعه؛ يحذف «إزالة النسخة من iCloud» في الإعدادات › iCloud نسخة iCloud؛ احذف التطبيق لإزالة كل شيء.\n\nالتواصل\ngithub.com/sidimam/unraid-drive/issues — السياسة الكاملة: sidimam.github.io/unraid-drive",
}
for l, t in PRIVACY_TEXT.items():
    assert len(t) <= 4000, (l, "privacyPolicyText", len(t))

# App Store Connect locale codes for the META keys.
ASC_LOCALE = {"en-US": "en-US", "it": "it", "es": "es-ES", "fr": "fr-FR", "de": "de-DE", "zh-Hans": "zh-Hans", "ar": "ar-SA"}
MAC_HEADER = {"it": "SU MAC", "es": "EN EL MAC", "fr": "SUR MAC", "de": "AUF DEM MAC", "zh-Hans": "在 Mac 上", "ar": "على Mac", "en-US": "ON THE MAC"}

def tv_description(locale):
    """The tvOS listing: the description with the Apple TV paragraph before the Mac section; the Mac section is
    dropped when the result would exceed the 4000-character limit (the store used to truncate it mid-sentence)."""
    paras = META[locale]["description"].split("\n\n")
    mac = [i for i, p in enumerate(paras) if p.split("\n")[0] == MAC_HEADER[locale]]
    tv = TV_PARAGRAPH[ASC_LOCALE[locale]]
    if mac: paras.insert(mac[0], tv)
    else: paras.insert(len(paras) - 2, tv)
    text = "\n\n".join(paras)
    if len(text) > 4000 and mac:
        del paras[mac[0] + 1]
        text = "\n\n".join(paras)
    if len(text) > 4000:  # still too long: keep only the first sentence of the "for iOS 27…" section
        sec = [i for i, p in enumerate(paras) if "27" in p.split("\n")[0]][0]
        cut = paras[sec].rfind(". ")
        if cut > 0: paras[sec] = paras[sec][:cut + 1]
        text = "\n\n".join(paras)
    if len(text) > 4000:  # last resort: the app-icon bullet means nothing on a TV
        feats = [i for i, p in enumerate(paras) if p.count("\n• ") >= 5][0]
        lines = paras[feats].split("\n")
        icon = [i for i, l in enumerate(lines) if any(w in l for w in ("icon", "icona", "icono", "icône", "Symbol", "图标", "أيقونة"))]
        if icon: del lines[icon[0]]
        paras[feats] = "\n".join(lines)
        text = "\n\n".join(paras)
    assert len(text) <= 4000, (locale, "tv description", len(text))
    return text

TV_DESCRIPTION = {l: tv_description(l) for l in META}
