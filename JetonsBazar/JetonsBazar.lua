-- Jetons du Bazar : suivi des jetons de bazar par personnage (Ascension CoA, client 3.3.5a)
local ADDON = "JetonsBazar"

local f = CreateFrame("Frame", "JetonsBazarEvents")
local db, charKey, charData
local lastCount            -- dernière valeur lue pendant cette session (nil = pas encore lue)
local sessionStart, sessionGain = time(), 0
local dirty, updateDelay, periodic = true, 0, 0

------------------------------------------------------------------------
-- Langues (fr / en / de / es / ru / it / pt)
------------------------------------------------------------------------
-- Même choix de langues que l'addon de traduction CoA Translate by Strez,
-- plus l'anglais. Le russe utilise une police cyrillique fournie avec l'addon.
local LANGS = { "fr", "en", "de", "es", "ru", "it", "pt" }
local LANG_NAMES = {
    fr = "Français", en = "English", de = "Deutsch", es = "Español",
    ru = "Русский", it = "Italiano", pt = "Português",
}
-- Codes du client (GetLocale) et de CoA Translate (CoAFR_Reglages.langue)
local LOCALE_TO_LANG = {
    frFR = "fr", enUS = "en", enGB = "en", deDE = "de", esES = "es", esMX = "es",
    ruRU = "ru", itIT = "it", ptBR = "pt", ptPT = "pt",
}
local FONT_CYR = "Interface\\AddOns\\JetonsBazar\\Fonts\\DejaVuSansCondensed.ttf"

local LOCALES = {
    fr = {
        TITLE = "Jetons du Bazar", PREFIX = "Jetons", THOUSANDS = " ",
        SRC_CURRENCY = "monnaie", SRC_ITEM = "objet", SRC_NONE = "introuvable",
        LAST_HOUR = "Dernière heure", LAST_DAY = "Dernières 24 h", TODAY = "Aujourd'hui",
        WEEK_AVG = "Moyenne / jour (7 j)", SESSION = "Session : +%s", PER_HOUR = "%s / h",
        RATE_IN = "(rythme dans %d min)", ALL_CHARS = "Tous les personnages", TOKENS_24H = "Jetons (24 h)",
        TOTAL = "Total", TOKENS = "Jetons",
        TIP_LEFT = "Clic gauche : afficher / masquer", TIP_RIGHT = "Clic droit : résumé dans le chat",
        TIP_SHIFT = "Maj + clic : choisir la langue", TIP_DRAG = "Glisser : déplacer autour de la minimap",
        TIP_RESIZE = "Glisser pour redimensionner. Clic droit : taille par défaut.",
        TIP_LOCK = "Ctrl + clic : verrouiller / déverrouiller la fenêtre",
        LOCKED = "Fenêtre verrouillée : elle ne peut plus être déplacée ni redimensionnée.", UNLOCKED = "Fenêtre déverrouillée : vous pouvez de nouveau la déplacer et la redimensionner.",
        LOCK_BTN_LOCKED = "Fenêtre verrouillée. Cliquez pour la déverrouiller.", LOCK_BTN_UNLOCKED = "Fenêtre déverrouillée. Cliquez pour la verrouiller.",
        INFO = "%s : %s jetons | heure +%s | 24 h +%s | aujourd'hui +%s",
        DEBUG = "Lecture : %s (%s), itemID = %s",
        ID_SET = "Identifiant de l'objet réglé sur %d.", ID_USAGE = "Usage : /jetons id <numéro> ou glisser l'objet dans le chat.",
        MM_HIDDEN = "Bouton de la minimap masqué.", MM_SHOWN = "Bouton de la minimap affiché.",
        RESET = "Historique des gains de %s remis à zéro.",
        REMOVED = "%s retiré de la liste.", NOT_FOUND = "Personnage introuvable : %s",
        LANG_SET = "Langue réglée sur le français.", LANG_USAGE = "Usage : /jetons lang fr | en | de | es | ru | it | pt | auto",
        LANG_AUTO = "Automatique (langue du jeu)", LANG_AUTO_SET = "Langue automatique : %s.",
        LANG_BTN = "Langue : %s. Cliquez pour en changer.", LANG_TITLE = "Langue",
        SIZE_RESET = "Taille de la fenêtre réinitialisée.",
        HELP = {
            "Commandes (/jetons, /jb ou /bazaar) :",
            "/jetons : afficher ou masquer la fenêtre",
            "/jetons info : résumé dans le chat",
            "/jetons minimap : afficher ou masquer le bouton de la minimap",
            "/jetons lang <code> : choisir la langue (fr, en, de, es, ru, it, pt, auto)",
            "/jetons taille : remettre la fenêtre à sa taille par défaut",
            "/jetons verrou : verrouiller ou déverrouiller la position de la fenêtre",
            "/jetons reset : effacer l'historique de gains de ce personnage",
            "/jetons suppr <nom> : retirer un personnage de la liste",
            "/jetons id <numéro|lien> : forcer l'objet suivi",
            "/jetons debug : voir comment les jetons sont détectés",
        },
    },
    en = {
        TITLE = "Bazaar Token", PREFIX = "Bazaar Token", THOUSANDS = ",",
        SRC_CURRENCY = "currency tab", SRC_ITEM = "item", SRC_NONE = "not found",
        LAST_HOUR = "Last hour", LAST_DAY = "Last 24 hours", TODAY = "Today",
        WEEK_AVG = "Daily average (7 days)", SESSION = "This session: +%s", PER_HOUR = "%s per hour",
        RATE_IN = "(rate shown in %d min)", ALL_CHARS = "All characters", TOKENS_24H = "Tokens (last 24h)",
        TOTAL = "Total", TOKENS = "Tokens",
        TIP_LEFT = "Left-click: show / hide the window", TIP_RIGHT = "Right-click: print a summary in chat",
        TIP_SHIFT = "Shift-click: choose the language", TIP_DRAG = "Drag: move around the minimap",
        TIP_RESIZE = "Drag to resize. Right-click to reset the size.",
        TIP_LOCK = "Ctrl-click: lock / unlock the window",
        LOCKED = "Window locked: it can no longer be moved or resized.", UNLOCKED = "Window unlocked: you can move and resize it again.",
        LOCK_BTN_LOCKED = "Window locked. Click to unlock.", LOCK_BTN_UNLOCKED = "Window unlocked. Click to lock it in place.",
        INFO = "%s: %s tokens | last hour +%s | last 24h +%s | today +%s",
        DEBUG = "Detection: %s (%s), item ID = %s",
        ID_SET = "Tracked item ID set to %d.", ID_USAGE = "Usage: /jetons id <number>, or shift-click the item into the chat box.",
        MM_HIDDEN = "Minimap button hidden.", MM_SHOWN = "Minimap button shown.",
        RESET = "%s's gain history has been cleared.",
        REMOVED = "%s has been removed from the list.", NOT_FOUND = "Character not found: %s",
        LANG_SET = "Language set to English.", LANG_USAGE = "Usage: /jetons lang fr | en | de | es | ru | it | pt | auto",
        LANG_AUTO = "Automatic (game language)", LANG_AUTO_SET = "Automatic language: %s.",
        LANG_BTN = "Language: %s. Click to change it.", LANG_TITLE = "Language",
        SIZE_RESET = "Window size reset.",
        HELP = {
            "Commands (/jetons, /jb or /bazaar):",
            "/jetons - show or hide the window",
            "/jetons info - print a summary in chat",
            "/jetons minimap - show or hide the minimap button",
            "/jetons lang <code> - choose the language (fr, en, de, es, ru, it, pt, auto)",
            "/jetons size - reset the window size",
            "/jetons lock - lock or unlock the window position",
            "/jetons reset - clear this character's gain history",
            "/jetons remove <name> - remove a character from the list",
            "/jetons id <number|link> - force the tracked item",
            "/jetons debug - show how tokens are detected",
        },
    },
    de = {
        TITLE = "Basarmarken", PREFIX = "Basarmarken", THOUSANDS = ".",
        SRC_CURRENCY = "Währung", SRC_ITEM = "Gegenstand", SRC_NONE = "nicht gefunden",
        LAST_HOUR = "Letzte Stunde", LAST_DAY = "Letzte 24 Std.", TODAY = "Heute",
        WEEK_AVG = "Tagesdurchschnitt (7 Tage)", SESSION = "Sitzung: +%s", PER_HOUR = "%s pro Std.",
        RATE_IN = "(Rate in %d Min.)", ALL_CHARS = "Alle Charaktere", TOKENS_24H = "Marken (24 Std.)",
        TOTAL = "Gesamt", TOKENS = "Marken",
        TIP_LEFT = "Linksklick: Fenster ein- / ausblenden", TIP_RIGHT = "Rechtsklick: Zusammenfassung im Chat",
        TIP_SHIFT = "Umschalt + Klick: Sprache wählen", TIP_DRAG = "Ziehen: um die Minikarte verschieben",
        TIP_RESIZE = "Ziehen, um die Größe zu ändern. Rechtsklick: Standardgröße.",
        TIP_LOCK = "Strg + Klick: Fenster sperren / entsperren",
        LOCKED = "Fenster gesperrt: Es kann nicht mehr verschoben oder in der Größe geändert werden.", UNLOCKED = "Fenster entsperrt: Du kannst es wieder verschieben und seine Größe ändern.",
        LOCK_BTN_LOCKED = "Fenster gesperrt. Klicken zum Entsperren.", LOCK_BTN_UNLOCKED = "Fenster entsperrt. Klicken zum Sperren.",
        INFO = "%s: %s Marken | letzte Stunde +%s | 24 Std. +%s | heute +%s",
        DEBUG = "Erkennung: %s (%s), Gegenstands-ID = %s",
        ID_SET = "Gegenstands-ID auf %d gesetzt.", ID_USAGE = "Verwendung: /jetons id <Nummer>, oder den Gegenstand per Umschalt + Klick in die Chatzeile einfügen.",
        MM_HIDDEN = "Minikarten-Button ausgeblendet.", MM_SHOWN = "Minikarten-Button eingeblendet.",
        RESET = "Verlauf der Gewinne von %s gelöscht.",
        REMOVED = "%s wurde aus der Liste entfernt.", NOT_FOUND = "Charakter nicht gefunden: %s",
        LANG_SET = "Sprache auf Deutsch eingestellt.", LANG_USAGE = "Verwendung: /jetons lang fr | en | de | es | ru | it | pt | auto",
        LANG_AUTO = "Automatisch (Spielsprache)", LANG_AUTO_SET = "Automatische Sprache: %s.",
        LANG_BTN = "Sprache: %s. Klicken zum Ändern.", LANG_TITLE = "Sprache",
        SIZE_RESET = "Fenstergröße zurückgesetzt.",
        HELP = {
            "Befehle (/jetons, /jb oder /bazaar):",
            "/jetons - Fenster ein- oder ausblenden",
            "/jetons info - Zusammenfassung im Chat",
            "/jetons minimap - Minikarten-Button ein- oder ausblenden",
            "/jetons lang <Code> - Sprache wählen (fr, en, de, es, ru, it, pt, auto)",
            "/jetons size - Fenstergröße zurücksetzen",
            "/jetons lock - Fensterposition sperren oder entsperren",
            "/jetons reset - Gewinnverlauf dieses Charakters löschen",
            "/jetons remove <Name> - Charakter aus der Liste entfernen",
            "/jetons id <Nummer|Link> - verfolgten Gegenstand festlegen",
            "/jetons debug - zeigen, wie die Marken erkannt werden",
        },
    },
    es = {
        TITLE = "Fichas del Bazar", PREFIX = "Fichas del Bazar", THOUSANDS = ".",
        SRC_CURRENCY = "moneda", SRC_ITEM = "objeto", SRC_NONE = "no encontrado",
        LAST_HOUR = "Última hora", LAST_DAY = "Últimas 24 h", TODAY = "Hoy",
        WEEK_AVG = "Media diaria (7 días)", SESSION = "Sesión: +%s", PER_HOUR = "%s / h",
        RATE_IN = "(ritmo en %d min)", ALL_CHARS = "Todos los personajes", TOKENS_24H = "Fichas (24 h)",
        TOTAL = "Total", TOKENS = "Fichas",
        TIP_LEFT = "Clic izquierdo: mostrar / ocultar la ventana", TIP_RIGHT = "Clic derecho: resumen en el chat",
        TIP_SHIFT = "Mayús + clic: elegir el idioma", TIP_DRAG = "Arrastrar: mover alrededor del minimapa",
        TIP_RESIZE = "Arrastra para cambiar el tamaño. Clic derecho: tamaño por defecto.",
        TIP_LOCK = "Ctrl + clic: bloquear / desbloquear la ventana",
        LOCKED = "Ventana bloqueada: ya no se puede mover ni cambiar de tamaño.", UNLOCKED = "Ventana desbloqueada: puedes volver a moverla y cambiar su tamaño.",
        LOCK_BTN_LOCKED = "Ventana bloqueada. Haz clic para desbloquearla.", LOCK_BTN_UNLOCKED = "Ventana desbloqueada. Haz clic para bloquearla.",
        INFO = "%s: %s fichas | última hora +%s | 24 h +%s | hoy +%s",
        DEBUG = "Detección: %s (%s), ID del objeto = %s",
        ID_SET = "ID del objeto seguido: %d.", ID_USAGE = "Uso: /jetons id <número>, o Mayús + clic en el objeto para enlazarlo en el chat.",
        MM_HIDDEN = "Botón del minimapa oculto.", MM_SHOWN = "Botón del minimapa visible.",
        RESET = "Historial de ganancias de %s borrado.",
        REMOVED = "%s se ha quitado de la lista.", NOT_FOUND = "Personaje no encontrado: %s",
        LANG_SET = "Idioma cambiado a español.", LANG_USAGE = "Uso: /jetons lang fr | en | de | es | ru | it | pt | auto",
        LANG_AUTO = "Automático (idioma del juego)", LANG_AUTO_SET = "Idioma automático: %s.",
        LANG_BTN = "Idioma: %s. Haz clic para cambiarlo.", LANG_TITLE = "Idioma",
        SIZE_RESET = "Tamaño de la ventana restablecido.",
        HELP = {
            "Comandos (/jetons, /jb o /bazaar):",
            "/jetons - mostrar u ocultar la ventana",
            "/jetons info - resumen en el chat",
            "/jetons minimap - mostrar u ocultar el botón del minimapa",
            "/jetons lang <código> - elegir el idioma (fr, en, de, es, ru, it, pt, auto)",
            "/jetons size - restablecer el tamaño de la ventana",
            "/jetons lock - bloquear o desbloquear la posición de la ventana",
            "/jetons reset - borrar el historial de ganancias de este personaje",
            "/jetons remove <nombre> - quitar un personaje de la lista",
            "/jetons id <número|enlace> - forzar el objeto seguido",
            "/jetons debug - ver cómo se detectan las fichas",
        },
    },
    ru = {
        TITLE = "Жетоны Базара", PREFIX = "Жетоны Базара", THOUSANDS = " ",
        SRC_CURRENCY = "валюта", SRC_ITEM = "предмет", SRC_NONE = "не найдено",
        LAST_HOUR = "Последний час", LAST_DAY = "Последние 24 ч", TODAY = "Сегодня",
        WEEK_AVG = "В среднем за день (7 дн.)", SESSION = "Сеанс: +%s", PER_HOUR = "%s в час",
        RATE_IN = "(темп через %d мин.)", ALL_CHARS = "Все персонажи", TOKENS_24H = "Жетоны (24 ч)",
        TOTAL = "Всего", TOKENS = "Жетоны",
        TIP_LEFT = "Левый клик: показать / скрыть окно", TIP_RIGHT = "Правый клик: сводка в чат",
        TIP_SHIFT = "Shift + клик: выбрать язык", TIP_DRAG = "Перетаскивание: двигать вокруг миникарты",
        TIP_RESIZE = "Потяните, чтобы изменить размер. Правый клик: размер по умолчанию.",
        TIP_LOCK = "Ctrl + клик: закрепить / открепить окно",
        LOCKED = "Окно закреплено: его больше нельзя перемещать или менять его размер.", UNLOCKED = "Окно откреплено: его снова можно перемещать и менять его размер.",
        LOCK_BTN_LOCKED = "Окно закреплено. Нажмите, чтобы открепить.", LOCK_BTN_UNLOCKED = "Окно откреплено. Нажмите, чтобы закрепить.",
        INFO = "%s: жетонов %s | за час +%s | за 24 ч +%s | сегодня +%s",
        DEBUG = "Обнаружение: %s (%s), ID предмета = %s",
        ID_SET = "ID отслеживаемого предмета: %d.", ID_USAGE = "Использование: /jetons id <номер> или Shift + клик по предмету, чтобы вставить его в чат.",
        MM_HIDDEN = "Кнопка у миникарты скрыта.", MM_SHOWN = "Кнопка у миникарты показана.",
        RESET = "История заработка персонажа %s очищена.",
        REMOVED = "%s удалён из списка.", NOT_FOUND = "Персонаж не найден: %s",
        LANG_SET = "Выбран русский язык.", LANG_USAGE = "Использование: /jetons lang fr | en | de | es | ru | it | pt | auto",
        LANG_AUTO = "Автоматически (язык игры)", LANG_AUTO_SET = "Автоматический язык: %s.",
        LANG_BTN = "Язык: %s. Нажмите, чтобы сменить.", LANG_TITLE = "Язык",
        SIZE_RESET = "Размер окна сброшен.",
        HELP = {
            "Команды (/jetons, /jb или /bazaar):",
            "/jetons - показать или скрыть окно",
            "/jetons info - сводка в чат",
            "/jetons minimap - показать или скрыть кнопку у миникарты",
            "/jetons lang <код> - выбрать язык (fr, en, de, es, ru, it, pt, auto)",
            "/jetons size - сбросить размер окна",
            "/jetons lock - закрепить или открепить окно",
            "/jetons reset - очистить историю заработка этого персонажа",
            "/jetons remove <имя> - удалить персонажа из списка",
            "/jetons id <номер|ссылка> - задать отслеживаемый предмет",
            "/jetons debug - показать, как определяются жетоны",
        },
    },
    it = {
        TITLE = "Gettoni del Bazar", PREFIX = "Gettoni del Bazar", THOUSANDS = ".",
        SRC_CURRENCY = "valuta", SRC_ITEM = "oggetto", SRC_NONE = "non trovato",
        LAST_HOUR = "Ultima ora", LAST_DAY = "Ultime 24 ore", TODAY = "Oggi",
        WEEK_AVG = "Media giornaliera (7 giorni)", SESSION = "Sessione: +%s", PER_HOUR = "%s / ora",
        RATE_IN = "(ritmo tra %d min)", ALL_CHARS = "Tutti i personaggi", TOKENS_24H = "Gettoni (24 h)",
        TOTAL = "Totale", TOKENS = "Gettoni",
        TIP_LEFT = "Clic sinistro: mostra / nascondi la finestra", TIP_RIGHT = "Clic destro: riepilogo in chat",
        TIP_SHIFT = "Maiusc + clic: scegli la lingua", TIP_DRAG = "Trascina: sposta intorno alla minimappa",
        TIP_RESIZE = "Trascina per ridimensionare. Clic destro: dimensione predefinita.",
        TIP_LOCK = "Ctrl + clic: blocca / sblocca la finestra",
        LOCKED = "Finestra bloccata: non può più essere spostata né ridimensionata.", UNLOCKED = "Finestra sbloccata: puoi di nuovo spostarla e ridimensionarla.",
        LOCK_BTN_LOCKED = "Finestra bloccata. Clicca per sbloccarla.", LOCK_BTN_UNLOCKED = "Finestra sbloccata. Clicca per bloccarla.",
        INFO = "%s: %s gettoni | ultima ora +%s | 24 h +%s | oggi +%s",
        DEBUG = "Rilevamento: %s (%s), ID oggetto = %s",
        ID_SET = "ID dell'oggetto impostato su %d.", ID_USAGE = "Uso: /jetons id <numero>, oppure Maiusc + clic sull'oggetto per inserirlo in chat.",
        MM_HIDDEN = "Pulsante della minimappa nascosto.", MM_SHOWN = "Pulsante della minimappa visibile.",
        RESET = "Cronologia dei guadagni di %s azzerata.",
        REMOVED = "%s è stato rimosso dall'elenco.", NOT_FOUND = "Personaggio non trovato: %s",
        LANG_SET = "Lingua impostata su italiano.", LANG_USAGE = "Uso: /jetons lang fr | en | de | es | ru | it | pt | auto",
        LANG_AUTO = "Automatica (lingua del gioco)", LANG_AUTO_SET = "Lingua automatica: %s.",
        LANG_BTN = "Lingua: %s. Clicca per cambiarla.", LANG_TITLE = "Lingua",
        SIZE_RESET = "Dimensione della finestra ripristinata.",
        HELP = {
            "Comandi (/jetons, /jb o /bazaar):",
            "/jetons - mostra o nascondi la finestra",
            "/jetons info - riepilogo in chat",
            "/jetons minimap - mostra o nascondi il pulsante della minimappa",
            "/jetons lang <codice> - scegli la lingua (fr, en, de, es, ru, it, pt, auto)",
            "/jetons size - ripristina la dimensione della finestra",
            "/jetons lock - blocca o sblocca la posizione della finestra",
            "/jetons reset - cancella la cronologia dei guadagni di questo personaggio",
            "/jetons remove <nome> - rimuovi un personaggio dall'elenco",
            "/jetons id <numero|link> - forza l'oggetto seguito",
            "/jetons debug - mostra come vengono rilevati i gettoni",
        },
    },
    pt = {
        TITLE = "Fichas do Bazar", PREFIX = "Fichas do Bazar", THOUSANDS = ".",
        SRC_CURRENCY = "moeda", SRC_ITEM = "item", SRC_NONE = "não encontrado",
        LAST_HOUR = "Última hora", LAST_DAY = "Últimas 24 h", TODAY = "Hoje",
        WEEK_AVG = "Média diária (7 dias)", SESSION = "Sessão: +%s", PER_HOUR = "%s / h",
        RATE_IN = "(ritmo em %d min)", ALL_CHARS = "Todos os personagens", TOKENS_24H = "Fichas (24 h)",
        TOTAL = "Total", TOKENS = "Fichas",
        TIP_LEFT = "Clique esquerdo: mostrar / ocultar a janela", TIP_RIGHT = "Clique direito: resumo no chat",
        TIP_SHIFT = "Shift + clique: escolher o idioma", TIP_DRAG = "Arrastar: mover ao redor do minimapa",
        TIP_RESIZE = "Arraste para redimensionar. Clique direito: tamanho padrão.",
        TIP_LOCK = "Ctrl + clique: travar / destravar a janela",
        LOCKED = "Janela travada: ela não pode mais ser movida nem redimensionada.", UNLOCKED = "Janela destravada: você pode movê-la e redimensioná-la novamente.",
        LOCK_BTN_LOCKED = "Janela travada. Clique para destravar.", LOCK_BTN_UNLOCKED = "Janela destravada. Clique para travá-la.",
        INFO = "%s: %s fichas | última hora +%s | 24 h +%s | hoje +%s",
        DEBUG = "Detecção: %s (%s), ID do item = %s",
        ID_SET = "ID do item definido como %d.", ID_USAGE = "Uso: /jetons id <número>, ou Shift + clique no item para colocá-lo no chat.",
        MM_HIDDEN = "Botão do minimapa oculto.", MM_SHOWN = "Botão do minimapa visível.",
        RESET = "Histórico de ganhos de %s apagado.",
        REMOVED = "%s foi removido da lista.", NOT_FOUND = "Personagem não encontrado: %s",
        LANG_SET = "Idioma definido como português.", LANG_USAGE = "Uso: /jetons lang fr | en | de | es | ru | it | pt | auto",
        LANG_AUTO = "Automático (idioma do jogo)", LANG_AUTO_SET = "Idioma automático: %s.",
        LANG_BTN = "Idioma: %s. Clique para mudar.", LANG_TITLE = "Idioma",
        SIZE_RESET = "Tamanho da janela redefinido.",
        HELP = {
            "Comandos (/jetons, /jb ou /bazaar):",
            "/jetons - mostrar ou ocultar a janela",
            "/jetons info - resumo no chat",
            "/jetons minimap - mostrar ou ocultar o botão do minimapa",
            "/jetons lang <código> - escolher o idioma (fr, en, de, es, ru, it, pt, auto)",
            "/jetons size - redefinir o tamanho da janela",
            "/jetons lock - travar ou destravar a posição da janela",
            "/jetons reset - apagar o histórico de ganhos deste personagem",
            "/jetons remove <nome> - remover um personagem da lista",
            "/jetons id <número|link> - forçar o item seguido",
            "/jetons debug - ver como as fichas são detectadas",
        },
    },
}

-- Langue choisie, sinon celle de CoA Translate, sinon celle du client.
local function AutoLang()
    local coa = CoAFR_Reglages and CoAFR_Reglages.langue
    if coa and LOCALE_TO_LANG[coa] then return LOCALE_TO_LANG[coa] end
    if not coa and IsAddOnLoaded and IsAddOnLoaded("CoA_FR") then return "fr" end
    return LOCALE_TO_LANG[GetLocale()] or "en"
end
local function CurrentLang()
    local lang = db and db.lang
    if lang and LOCALES[lang] then return lang end
    return AutoLang()
end
local function L(key)
    return LOCALES[CurrentLang()][key] or LOCALES.en[key] or LOCALES.fr[key]
end

-- Noms reconnus, en minuscules (anglais, français et noms utilisés par
-- CoA Translate dans les autres langues). Les paquets "100 Bazaar Tokens" sont ignorés.
local NAMES = {
    ["bazaar token"] = true, ["bazaar tokens"] = true,
    ["jeton de bazar"] = true, ["jetons de bazar"] = true,
    ["jeton bazar"] = true, ["jetons bazar"] = true,
    ["jeton du bazar"] = true, ["jetons du bazar"] = true,
    ["basarmarke"] = true, ["basarmarken"] = true,
    ["ficha del bazar"] = true, ["fichas del bazar"] = true,
    ["жетон базара"] = true, ["жетоны базара"] = true,
    ["gettone del bazar"] = true, ["gettoni del bazar"] = true,
    ["ficha do bazar"] = true, ["fichas do bazar"] = true,
}
local function IsTokenName(name)
    return name and NAMES[strlower(strtrim(name))] or false
end

-- Entoure un texte d'un code couleur : l'addon AscensionFR remplace les textes
-- qui correspondent exactement à un texte anglais connu (ex. « Bazaar Token »).
-- Avec le code couleur, le texte ne correspond plus et n'est pas retraduit.
local function C(text, color)
    if not text or text:find("^|c") then return text end
    return "|cff" .. (color or "ffffff") .. text .. "|r"
end

local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffffd100[" .. L("PREFIX") .. "]|r " .. msg) end

local function Fmt(n)
    n = math.floor((n or 0) + 0.5)
    local s = tostring(math.abs(n))
    local sep = L("THOUSANDS")
    local out = s:reverse():gsub("(%d%d%d)", "%1" .. sep):reverse()
    if out:sub(1, #sep) == sep then out = out:sub(#sep + 1) end
    return (n < 0 and "-" or "") .. out
end

------------------------------------------------------------------------
-- Polices : les polices du client anglais n'ont pas l'alphabet cyrillique.
-- En russe, les textes de l'addon (fenêtre, bulles d'aide) passent sur la
-- police DejaVu fournie dans le dossier Fonts.
------------------------------------------------------------------------
-- Chaque texte est créé avec un modèle du jeu (GameFontNormal…), donc il a
-- toujours une police valable ; en russe on lui met la police cyrillique.
local fontStrings = {}   -- { texte, nom du modèle }
local function SetCyr(fs, template)
    local _, size, flags = _G[template]:GetFont()
    if not (size and fs:SetFont(FONT_CYR, size, flags)) then
        fs:SetFontObject(_G[template])   -- police introuvable : on garde celle du jeu
    end
end
local function Track(fs, template)
    fontStrings[#fontStrings + 1] = { fs, template }
    if db and CurrentLang() == "ru" then SetCyr(fs, template) end
    return fs
end
local function NewText(parent, template)
    return Track(parent:CreateFontString(nil, "OVERLAY", template), template)
end

local function ApplyFonts()
    local cyr = CurrentLang() == "ru"
    for _, e in ipairs(fontStrings) do
        if cyr then SetCyr(e[1], e[2]) else e[1]:SetFontObject(_G[e[2]]) end
    end
end

-- Bulles d'aide : police cyrillique le temps de l'affichage, puis on remet
-- les polices d'origine quand la bulle se ferme.
local tipFonts
local function TipFonts()
    if tipFonts or CurrentLang() ~= "ru" then return end
    tipFonts = {}
    for _, fo in ipairs({ GameTooltipHeaderText, GameTooltipText, GameTooltipTextSmall }) do
        local path, size, flags = fo:GetFont()
        tipFonts[fo] = { path, size, flags }
        if not fo:SetFont(FONT_CYR, size, flags) then fo:SetFont(path, size, flags) end
    end
end
GameTooltip:HookScript("OnHide", function()
    if not tipFonts then return end
    for fo, v in pairs(tipFonts) do fo:SetFont(v[1], v[2], v[3]) end
    tipFonts = nil
end)
local function TipOwner(owner, anchor)
    GameTooltip:SetOwner(owner, anchor)
    TipFonts()
end

------------------------------------------------------------------------
-- Lecture du nombre de jetons
------------------------------------------------------------------------
local function ItemIDFromLink(link)
    return link and tonumber(link:match("item:(%d+)"))
end

-- 1) Onglet Monnaies
local function ReadCurrency()
    if not GetCurrencyListSize then return nil end
    for i = 1, GetCurrencyListSize() do
        local name, isHeader, _, _, _, count, _, _, itemID = GetCurrencyListInfo(i)
        if not isHeader and IsTokenName(name) then
            if itemID and itemID > 0 then db.itemID = db.itemID or itemID end
            return count or 0, L("SRC_CURRENCY")
        end
    end
    return nil
end

-- 2) Sacs : apprend l'identifiant de l'objet
local function LearnFromBags()
    for bag = 0, NUM_BAG_SLOTS do
        for slot = 1, GetContainerNumSlots(bag) do
            local link = GetContainerItemLink(bag, slot)
            if link then
                local name = link:match("%[(.-)%]")
                if IsTokenName(name) then
                    db.itemID = ItemIDFromLink(link)
                    return true
                end
            end
        end
    end
    return false
end

local function ReadCount()
    local c, src = ReadCurrency()
    if c then return c, src end
    if not db.itemID then LearnFromBags() end
    if db.itemID then
        return GetItemCount(db.itemID, true) or 0, L("SRC_ITEM") .. " " .. db.itemID
    end
    return nil, L("SRC_NONE")
end

------------------------------------------------------------------------
-- Statistiques
------------------------------------------------------------------------
local function Prune(c)
    local limit = time() - 30 * 86400
    local g = c.gains
    while g[1] and g[1][1] < limit do table.remove(g, 1) end
end

local function SumSince(c, t0)
    local s = 0
    for _, e in ipairs(c.gains) do if e[1] >= t0 then s = s + e[2] end end
    return s
end

local function Midnight()
    local d = date("*t")
    d.hour, d.min, d.sec = 0, 0, 0
    return time(d)
end

local function Stats(c)
    local now = time()
    return {
        hour  = SumSince(c, now - 3600),
        day   = SumSince(c, now - 86400),
        today = SumSince(c, Midnight()),
        week  = SumSince(c, now - 7 * 86400) / 7,
    }
end

------------------------------------------------------------------------
-- Mise à jour
------------------------------------------------------------------------
local Refresh -- défini plus bas (affichage)
local ApplyLang -- défini plus bas (langue)
local mm, UpdateMinimapIcon -- définis plus bas (bouton minimap)

local function Update()
    if not charData then return end
    local count = ReadCount()
    if not count then return end
    -- les 10 premières secondes servent de point de départ (les données du client se chargent)
    if lastCount and count ~= lastCount and time() - sessionStart > 10 then
        local delta = count - lastCount
        if delta > 0 then
            table.insert(charData.gains, { time(), delta })
            sessionGain = sessionGain + delta
        else
            charData.spent = (charData.spent or 0) - delta
        end
    end
    lastCount = count
    charData.count = count
    charData.lastSeen = time()
    Prune(charData)
    if Refresh then Refresh() end
    if UpdateMinimapIcon and mm:IsShown() then UpdateMinimapIcon() end
end

------------------------------------------------------------------------
-- Fenêtre
------------------------------------------------------------------------
local win = CreateFrame("Frame", "JetonsBazarFrame", UIParent)
win:SetWidth(280); win:SetHeight(200)
win:SetPoint("CENTER")
win:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
})
win:SetBackdropColor(0, 0, 0, 0.85)
win:SetMovable(true); win:EnableMouse(true); win:SetClampedToScreen(true)
win:RegisterForDrag("LeftButton")
win:SetScript("OnDragStart", function(self) if not db.locked then self:StartMoving() end end)
win:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    db.pos = { p, rp, x, y }
end)
win:Hide()

local title = NewText(win, "GameFontNormal")
title:SetPoint("TOP", 0, -10)

local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -2, -2)
close:SetScript("OnClick", function() win:Hide(); db.shown = false end)

local LINE_H = 14
win:SetResizable(true)
win:SetMinResize(220, 120)
win:SetMaxResize(900, 1000)

local function SavePos()
    local p, _, rp, x, y = win:GetPoint()
    db.pos = { p, rp, x, y }
end

-- zone de contenu avec défilement (molette)
local scroll = CreateFrame("ScrollFrame", "JetonsBazarScroll", win)
scroll:SetPoint("TOPLEFT", 8, -28)
scroll:SetPoint("BOTTOMRIGHT", -8, 20)
local content = CreateFrame("Frame", nil, scroll)
content:SetWidth(264); content:SetHeight(LINE_H)
scroll:SetScrollChild(content)
scroll:EnableMouseWheel(true)
scroll:SetScript("OnMouseWheel", function(self, delta)
    local maxScroll = math.max(0, content:GetHeight() - self:GetHeight())
    local v = self:GetVerticalScroll() - delta * LINE_H * 2
    self:SetVerticalScroll(math.max(0, math.min(maxScroll, v)))
end)
scroll:SetScript("OnSizeChanged", function(self, w)
    if w and w > 0 then content:SetWidth(w) end
    local maxScroll = math.max(0, content:GetHeight() - self:GetHeight())
    if self:GetVerticalScroll() > maxScroll then self:SetVerticalScroll(maxScroll) end
end)

-- poignée de redimensionnement (coin bas droit)
local grip = CreateFrame("Button", nil, win)
grip:SetWidth(16); grip:SetHeight(16)
grip:SetPoint("BOTTOMRIGHT", -4, 4)
grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
grip:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" then win:StartSizing("BOTTOMRIGHT") end
end)
grip:SetScript("OnMouseUp", function(self, button)
    if button == "LeftButton" then
        win:StopMovingOrSizing()
        db.size = { win:GetWidth(), win:GetHeight() }
        SavePos()
    elseif button == "RightButton" then
        db.size = nil
        win:SetWidth(280)
        Refresh()
        Print(L("SIZE_RESET"))
    end
end)
grip:SetScript("OnEnter", function(self)
    TipOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(C(L("TIP_RESIZE")))
    GameTooltip:Show()
end)
grip:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- bouton cadenas (en haut à gauche)
local lockBtn = CreateFrame("Button", nil, win)
lockBtn:SetWidth(18); lockBtn:SetHeight(18)
lockBtn:SetPoint("TOPLEFT", 6, -6)
local function ApplyLock()
    if db.locked then
        lockBtn:SetNormalTexture("Interface\\Buttons\\LockButton-Locked-Up")
        grip:Hide()
    else
        lockBtn:SetNormalTexture("Interface\\Buttons\\LockButton-Unlocked-Up")
        grip:Show()
    end
end
local function ToggleLock()
    db.locked = not db.locked
    ApplyLock()
    Print(db.locked and L("LOCKED") or L("UNLOCKED"))
end
lockBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
lockBtn:SetScript("OnClick", function(self)
    ToggleLock()
    self:GetScript("OnEnter")(self)
end)
lockBtn:SetScript("OnEnter", function(self)
    TipOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(C(db.locked and L("LOCK_BTN_LOCKED") or L("LOCK_BTN_UNLOCKED")))
    GameTooltip:Show()
end)
lockBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- bouton de langue (à droite du cadenas) et liste des langues
local langBtn = CreateFrame("Button", nil, win)
langBtn:SetWidth(24); langBtn:SetHeight(16)
langBtn:SetPoint("LEFT", lockBtn, "RIGHT", 2, 0)
local langBtnText = langBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
langBtnText:SetPoint("CENTER")
langBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")

local picker = CreateFrame("Frame", "JetonsBazarLangPicker", UIParent)
picker:SetFrameStrata("DIALOG")
picker:SetClampedToScreen(true)
picker:EnableMouse(true)
picker:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
})
picker:SetBackdropColor(0, 0, 0, 0.95)
picker:Hide()
tinsert(UISpecialFrames, "JetonsBazarLangPicker") -- Échap ferme la liste

local pickerTitle = NewText(picker, "GameFontNormal")
pickerTitle:SetPoint("TOP", 0, -8)

local PICK_H = 16
local pickerRows = {}
local PICK_CODES = { "auto" }
for _, code in ipairs(LANGS) do PICK_CODES[#PICK_CODES + 1] = code end
for i, code in ipairs(PICK_CODES) do
    local b = CreateFrame("Button", nil, picker)
    b:SetHeight(PICK_H)
    b:SetPoint("TOPLEFT", 8, -24 - (i - 1) * PICK_H)
    b:SetPoint("TOPRIGHT", -8, -24 - (i - 1) * PICK_H)
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    local check = b:CreateTexture(nil, "ARTWORK")
    check:SetWidth(14); check:SetHeight(14)
    check:SetPoint("LEFT", 0, 0)
    check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    local text
    if code == "ru" then -- toujours en cyrillique pour écrire « Русский »
        text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        SetCyr(text, "GameFontHighlightSmall")
    else
        text = NewText(b, "GameFontHighlightSmall")
    end
    text:SetPoint("LEFT", 18, 0)
    text:SetJustifyH("LEFT")
    b.check, b.text, b.code = check, text, code
    b:SetScript("OnClick", function(self)
        picker:Hide()
        SlashCmdList.JETONSBAZAR("lang " .. self.code)
    end)
    pickerRows[i] = b
end
picker:SetWidth(200)
picker:SetHeight(32 + #PICK_CODES * PICK_H)

local function UpdateLangWidgets()
    langBtnText:SetText(strupper(CurrentLang()))
    pickerTitle:SetText(L("LANG_TITLE"))
    local chosen = db and db.lang or "auto"
    for _, b in ipairs(pickerRows) do
        if b.code == "auto" then
            b.text:SetText(L("LANG_AUTO") .. " - " .. strupper(AutoLang()))
        else
            b.text:SetText(strupper(b.code) .. "  " .. LANG_NAMES[b.code])
        end
        if b.code == chosen then b.check:Show() else b.check:Hide() end
    end
end

-- Ouvre ou ferme la liste des langues sous le bouton donné.
local function ToggleLangPicker(anchor, point, relPoint)
    if picker:IsShown() and picker.anchor == anchor then picker:Hide() return end
    UpdateLangWidgets()
    picker.anchor = anchor
    picker:ClearAllPoints()
    picker:SetPoint(point or "TOPLEFT", anchor, relPoint or "BOTTOMLEFT", 0, -2)
    picker:Show()
end

langBtn:SetScript("OnClick", function(self)
    GameTooltip:Hide()
    ToggleLangPicker(self)
end)
langBtn:SetScript("OnEnter", function(self)
    TipOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(C(string.format(L("LANG_BTN"), LANG_NAMES[CurrentLang()])))
    GameTooltip:Show()
end)
langBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

local lines = {}
local function Line(i)
    if not lines[i] then
        local l = NewText(content, "GameFontHighlightSmall")
        local r = NewText(content, "GameFontHighlightSmall")
        l:SetPoint("TOPLEFT", 6, -(i - 1) * LINE_H)
        r:SetPoint("TOPRIGHT", -6, -(i - 1) * LINE_H)
        l:SetJustifyH("LEFT"); r:SetJustifyH("RIGHT")
        lines[i] = { l = l, r = r }
    end
    return lines[i]
end

local function ClassColor(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255) end
    return "|cffffffff"
end

function Refresh()
    if not win:IsShown() or not charData then return end
    local n = 0
    local function Add(left, right)
        n = n + 1
        local ln = Line(n)
        ln.l:SetText(C(left) or ""); ln.r:SetText(C(right) or "")
        ln.l:Show(); ln.r:Show()
    end

    title:SetText(C(L("TITLE"), "ffd100"))
    local s = Stats(charData)
    local elapsed = time() - sessionStart
    Add("|cffffd100" .. UnitName("player") .. "|r", lastCount and Fmt(lastCount) or "|cffff5555?|r")
    Add(L("LAST_HOUR"), "+" .. Fmt(s.hour))
    Add(L("LAST_DAY"), "+" .. Fmt(s.day))
    Add(L("TODAY"), "+" .. Fmt(s.today))
    Add(L("WEEK_AVG"), Fmt(s.week))
    if elapsed >= 300 then
        Add(string.format(L("SESSION"), Fmt(sessionGain)), string.format(L("PER_HOUR"), Fmt(sessionGain * 3600 / elapsed)))
    else
        Add(string.format(L("SESSION"), Fmt(sessionGain)), "|cff888888" .. string.format(L("RATE_IN"), math.ceil((300 - elapsed) / 60)) .. "|r")
    end
    Add(" ", " ")
    Add("|cffffd100" .. L("ALL_CHARS") .. "|r", "|cffffd100" .. L("TOKENS_24H") .. "|r")

    local list, total, totalDay = {}, 0, 0
    for key, c in pairs(db.chars) do list[#list + 1] = { key = key, c = c } end
    table.sort(list, function(a, b) return (a.c.count or 0) > (b.c.count or 0) end)
    for _, e in ipairs(list) do
        local d = SumSince(e.c, time() - 86400)
        total, totalDay = total + (e.c.count or 0), totalDay + d
        Add(ClassColor(e.c.class) .. (e.c.name or e.key) .. "|r",
            Fmt(e.c.count or 0) .. "  |cff00ff00(+" .. Fmt(d) .. ")|r")
    end
    Add("|cffffd100" .. L("TOTAL") .. "|r", "|cffffd100" .. Fmt(total) .. "|r  |cff00ff00(+" .. Fmt(totalDay) .. ")|r")

    for i = n + 1, #lines do lines[i].l:Hide(); lines[i].r:Hide() end
    content:SetHeight(n * LINE_H)
    if not db.size then win:SetHeight(n * LINE_H + 52) end
end

win:SetScript("OnShow", function() Refresh() end)

------------------------------------------------------------------------
-- Bouton autour de la minimap
------------------------------------------------------------------------
local DEFAULT_ICON = "Interface\\Icons\\INV_Misc_Coin_17"
mm = CreateFrame("Button", "JetonsBazarMinimapButton", Minimap)
mm:SetWidth(31); mm:SetHeight(31)
mm:SetFrameStrata("MEDIUM"); mm:SetFrameLevel(8)
mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")
mm:RegisterForDrag("LeftButton")
mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

local mmIcon = mm:CreateTexture(nil, "BACKGROUND")
mmIcon:SetWidth(20); mmIcon:SetHeight(20)
mmIcon:SetPoint("TOPLEFT", 7, -5)
mmIcon:SetTexture(DEFAULT_ICON)
mmIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local mmBorder = mm:CreateTexture(nil, "OVERLAY")
mmBorder:SetWidth(53); mmBorder:SetHeight(53)
mmBorder:SetPoint("TOPLEFT")
mmBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

local function PlaceMinimapButton()
    local a = math.rad(db.minimapAngle or 210)
    local r = (Minimap:GetWidth() / 2) + 10
    mm:ClearAllPoints()
    mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

function UpdateMinimapIcon()
    local tex
    if GetCurrencyListSize then
        for i = 1, GetCurrencyListSize() do
            local name, isHeader, _, _, _, _, _, icon = GetCurrencyListInfo(i)
            if not isHeader and IsTokenName(name) and icon then tex = icon break end
        end
    end
    if not tex and db.itemID then tex = GetItemIcon(db.itemID) end
    mmIcon:SetTexture(tex or DEFAULT_ICON)
end

local function DragUpdate()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    cx, cy = cx / scale, cy / scale
    db.minimapAngle = math.deg(math.atan2(cy - my, cx - mx)) % 360
    PlaceMinimapButton()
end

mm:SetScript("OnDragStart", function(self)
    self:LockHighlight()
    self:SetScript("OnUpdate", DragUpdate)
end)
mm:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
    self:UnlockHighlight()
end)
mm:SetScript("OnClick", function(self, button)
    if IsControlKeyDown() then
        ToggleLock()
    elseif IsShiftKeyDown() then
        GameTooltip:Hide()
        ToggleLangPicker(self, "TOPRIGHT", "BOTTOMLEFT")
    elseif button == "RightButton" then
        SlashCmdList.JETONSBAZAR("info")
    else
        SlashCmdList.JETONSBAZAR("")
    end
end)
mm:SetScript("OnEnter", function(self)
    TipOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(C(L("TITLE"), "ffd100"))
    if charData then
        local st = Stats(charData)
        GameTooltip:AddDoubleLine(C(L("TOKENS")), C(lastCount and Fmt(lastCount) or "?"))
        GameTooltip:AddDoubleLine(C(L("LAST_HOUR")), C("+" .. Fmt(st.hour), "00ff00"))
        GameTooltip:AddDoubleLine(C(L("LAST_DAY")), C("+" .. Fmt(st.day), "00ff00"))
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(C(L("TIP_LEFT"), "b3b3b3"))
    GameTooltip:AddLine(C(L("TIP_RIGHT"), "b3b3b3"))
    GameTooltip:AddLine(C(L("TIP_SHIFT"), "b3b3b3"))
    GameTooltip:AddLine(C(L("TIP_DRAG"), "b3b3b3"))
    GameTooltip:AddLine(C(L("TIP_LOCK"), "b3b3b3"))
    GameTooltip:Show()
end)
mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
mm:Hide()

local function ApplyMinimapSetting()
    if db.minimapHidden then mm:Hide() else PlaceMinimapButton(); UpdateMinimapIcon(); mm:Show() end
end

------------------------------------------------------------------------
-- Événements
------------------------------------------------------------------------
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        JetonsBazarDB = JetonsBazarDB or {}
        db = JetonsBazarDB
        db.chars = db.chars or {}
        local name, realm = UnitName("player"), GetRealmName()
        charKey = realm .. " - " .. name
        db.chars[charKey] = db.chars[charKey] or { gains = {} }
        charData = db.chars[charKey]
        charData.gains = charData.gains or {}
        charData.name = name
        charData.realm = realm
        local _, class = UnitClass("player")
        charData.class = class
        if db.pos then
            win:ClearAllPoints()
            win:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
        end
        if db.size then win:SetWidth(db.size[1]); win:SetHeight(db.size[2]) end
        ApplyLock()
        ApplyFonts()
        UpdateLangWidgets()
        if db.shown then win:Show() end
        ApplyMinimapSetting()
        for _, e in ipairs({ "BAG_UPDATE", "CURRENCY_DISPLAY_UPDATE", "PLAYER_ENTERING_WORLD",
                             "BANKFRAME_OPENED", "PLAYERBANKSLOTS_CHANGED", "CHAT_MSG_LOOT",
                             "CHAT_MSG_CURRENCY", "MERCHANT_UPDATE" }) do
            pcall(self.RegisterEvent, self, e)
        end
    end
    dirty, updateDelay = true, 0.5
end)

f:SetScript("OnUpdate", function(self, elapsed)
    if not db then return end
    periodic = periodic + elapsed
    if periodic >= 30 then periodic = 0; dirty = true end
    if dirty then
        updateDelay = updateDelay - elapsed
        if updateDelay <= 0 then dirty = false; updateDelay = 0.5; Update() end
    end
end)

------------------------------------------------------------------------
-- Commandes
------------------------------------------------------------------------
function ApplyLang()
    ApplyFonts()
    UpdateLangWidgets()
    Refresh()
end

SLASH_JETONSBAZAR1, SLASH_JETONSBAZAR2, SLASH_JETONSBAZAR3 = "/jetons", "/jb", "/bazaar"
SlashCmdList.JETONSBAZAR = function(msg)
    local cmd, arg = (msg or ""):match("^(%S*)%s*(.-)$")
    cmd = strlower(cmd or "")
    if cmd == "" then
        if win:IsShown() then win:Hide(); db.shown = false else win:Show(); db.shown = true end
    elseif cmd == "info" then
        Update()
        local s = Stats(charData)
        Print(string.format(L("INFO"),
            UnitName("player"), lastCount and Fmt(lastCount) or "?", Fmt(s.hour), Fmt(s.day), Fmt(s.today)))
    elseif cmd == "debug" then
        local c, src = ReadCount()
        Print(string.format(L("DEBUG"), tostring(c), tostring(src), tostring(db.itemID)))
    elseif cmd == "id" then
        local id = tonumber(arg) or ItemIDFromLink(arg)
        if id then db.itemID = id; lastCount = nil; Update(); Print(string.format(L("ID_SET"), id))
        else Print(L("ID_USAGE")) end
    elseif cmd == "minimap" then
        db.minimapHidden = not db.minimapHidden
        ApplyMinimapSetting()
        Print(db.minimapHidden and L("MM_HIDDEN") or L("MM_SHOWN"))
    elseif cmd == "lang" or cmd == "langue" or cmd == "language" then
        local lang = LOCALE_TO_LANG[arg or ""] or strlower(arg or "")
        if lang == "auto" or LOCALES[lang] then
            db.lang = (lang ~= "auto") and lang or nil
            ApplyLang()
            if lang == "auto" then
                Print(string.format(L("LANG_AUTO_SET"), LANG_NAMES[CurrentLang()]))
            else
                Print(L("LANG_SET"))
            end
        else
            Print(L("LANG_USAGE"))
        end
    elseif cmd == "reset" then
        charData.gains, charData.spent, sessionGain = {}, 0, 0
        Print(string.format(L("RESET"), UnitName("player")))
        Refresh()
    elseif cmd == "verrou" or cmd == "lock" or cmd == "unlock" then
        ToggleLock()
    elseif cmd == "taille" or cmd == "size" then
        db.size = nil
        win:SetWidth(280)
        Refresh()
        Print(L("SIZE_RESET"))
    elseif (cmd == "suppr" or cmd == "remove") and arg ~= "" then
        local found
        for key, c in pairs(db.chars) do
            if strlower(c.name or "") == strlower(arg) and key ~= charKey then db.chars[key] = nil; found = true end
        end
        Print(found and string.format(L("REMOVED"), arg) or string.format(L("NOT_FOUND"), arg))
        Refresh()
    else
        for _, line in ipairs(L("HELP")) do Print(line) end
    end
end
