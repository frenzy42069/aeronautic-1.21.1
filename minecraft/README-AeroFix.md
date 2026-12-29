# aeronautic-1.21.1 — проверка мира test
26.12.2026 • Minecraft 1.21.1 • NeoForge 21.1.268

В logs/latest.log сравнивали первую загрузку и повторный вход после 01:41:03. Датапак saves/test/datapacks/AeroFix-1.21.1.zip загрузился автоматически. Вход в 01:41:14 прошёл, затем сервер сохранял все три измерения. Ошибок записи не обнаружено.

## Что сработало
- В 01:41:06 загрузилось 11 108 рецептов вместо 11 097 (+11). Проверена загрузка, сами крафты не тестировались.
- Ошибки трёх таблиц добычи Tracks исчезли. Ошибка физики Sable для copycats:copycat_catwalk больше не повторялась.

## На следующую сессию
1. Copycats+ 3.0.11 и EMI 1.1.24. В 01:41:19 и 01:41:20 две клиентские задачи завершились с UnsupportedOperationException. CopycatsEMI.refreshItemList (строка 40) вызывает EmiRegistryImpl.addEmiStack (строка 91) для неизменяемой коллекции. Метка FATAL, но процесс продолжил работу. Проверить видимость предметов Copycats в EMI при повторном входе.
2. Tracks 1.0.1. В исходных тегах неверный регистр Tracks: вместо tracks: для mineable/axe, mineable/pickaxe и create:safe_nbt. Моя первая правка AeroFix неполная. В mineable/pickaxe и create:safe_nbt датапак добавляет отсутствующие tracks:suspension_track и tracks:track_drive_wheel. Сверить с реестром блоков и исправить адресно. Проверить добычу киркой и перенос данных в схемах.
3. Остались 289 ошибок чтения таблиц добычи. Из них dndecor — 256, cbcmoreshells — 17, create_connected — 16. Есть ссылки на незарегистрированные предметы. Часть относится к необязательным интеграциям. Не все ошибки означают потерю дропа у доступных блоков.
4. Пять незагруженных рецептов. Нет зарегистрированных обработчиков для cbcmoreshells:shell_fuzing, cbcmoreshells:shell_fuzing_deployer и cbc_at:munition/rocket/rocket_fuzing. В s_a_b:glassarmor результат ссылается на s_a_b:deleted_mod_element. В danicog:mixing/gingerbreadmanegg отсутствует ингредиент из create_confectionery.

Для повторной проверки сравнить свежий latest.log после второго входа в test. Старый журнал после перезапуска искать в logs за 26.12.2026. В эту проверку моды, датапак и мир не менялись.
