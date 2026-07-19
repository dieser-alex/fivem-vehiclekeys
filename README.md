<p align="center">
    <img src="https://i.imgur.com/da3XMxU.png" alt="Banner" width="100%">
</p>

<hr style="height:4px;border-width:0;background-color:rgba(90, 90, 90, 0.3)">
<br>

# FiveM Car Script

Ein einfaches Fahrzeugschlüssel-Skript für FiveM. Kein ESX, kein QBCore, keine Abhängigkeiten. Ein kleines Beispiel für sauberes Client-Server-Scripting.

## Was es macht

- Wer zuerst auf den Fahrersitz eines Fahrzeugs steigt, wird automatisch der Besitzer.

- Der Besitzer kann sein Fahrzeug per Tastendruck auf- und zuschließen. Die Tür ist dann wirklich zu, die Scheinwerfer blinken kurz, ein Sound spielt ab und der Charakter macht eine kurze Animation. Jeder dieser Effekte lässt sich in der `config.lua` einzeln an- oder ausschalten.

## Was es zeigen soll

- Client-Server-Architektur, bei der der Server immer das letzte Wort hat.

- Der Server prüft alles selbst, statt dem Client zu vertrauen. Zum Beispiel: sitzt der Spieler wirklich im Fahrersitz, bevor er die Schlüssel bekommt? Darf er das Fahrzeug überhaupt sperren?

- State Bags sorgen dafür, dass jeder Spieler den richtigen Sperr-Status sieht, auch wenn er das Fahrzeug erst später zu sehen bekommt.

- Einstellungen laufen über eine Config-Datei, nichts ist fest im Code verankert.

- Nutzt native GTA-Animationen, Sounds und Fahrzeug-Funktionen direkt, ganz ohne eigenes UI.

## Bekannte Einschränkungen

- Die Besitz-Daten liegen nur im Arbeitsspeicher und sind nach einem Neustart weg (keine Datenbank).

- Kein Teilen von Schlüsseln zwischen Spielern.

## License

MIT