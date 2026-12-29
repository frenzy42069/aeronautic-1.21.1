# Create Nuclear Tech 0.1 + Sable 2.0.7
Minecraft 1.21.1, NeoForge 21.1.268. Для сервера Aeronautic.

1. В консоли сервера выполни stop и дождись завершения Java.
2. Помести ZIP рядом со start.sh. Из этой папки выполни

    mkdir -p backup-cnt
    cp -n mods/createnucleartech-0.1.jar backup-cnt/
    unzip -o CNT-Sable-Fix-Arch.zip mods/createnucleartech-0.1.jar
    sha256sum mods/createnucleartech-0.1.jar
    bash start.sh

Ожидаемый SHA-256 после замены
9ec472c013995608088b88baba8c5411fa43e0e8abdce2bd7b1bbe816c400862

В mods должна быть одна копия Create Nuclear Tech. AeroNuclearFix остаётся установленным.
Для отката останови сервер и выполни
    cp backup-cnt/createnucleartech-0.1.jar mods/createnucleartech-0.1.jar

Проверка в игре — вернись к конструкции, где возникал сбой, с активным источником радиации. Проверь обычное облучение и показания сканера, в том числе за свинцовым экраном. Для подключения игрокам достаточно прежнего клиента. Для одиночной игры и LAN замени JAR у владельца мира.
