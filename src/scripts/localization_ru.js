log_info("akhenaten: localization_ru config started")

localization_ru = [
	{ key:"#TR_NO_PATCH_TITLE", text:""}
    { key:"#TR_NO_PATCH_MESSAGE", text:""}
    { key:"#TR_NO_EDITOR_TITLE", text:"Редактор карт не установлен"}
    { key:"#TR_NO_EDITOR_MESSAGE", text:"Файлы редактора карт в вашей версии игры отсутствуют."}
    { key:"#editor_generate_map", text:"Сгенерировать карту"}
    { key:"#main_menu_editor", text:"Редактор"}
    { key:"#main_menu_free_play", text:"Свободная игра"}
    { key:"#engine_switch_text", text:"Tutankhamun — оригинальная игра 2.1, заново написанная на C: те же правила, сохранения совместимы с оригиналом. Перейти в Tutankhamun?"}
    { key:"#engine_switch_switch", text:"Перейти"}
    { key:"#engine_switch_download", text:"Скачать"}
    { key:"#engine_switch_cancel", text:"Отмена"}
    { key:"#engine_switch_failed", text:"Не удалось запустить Tutankhamun"}
    { key:"#TR_INVALID_LANGUAGE_TITLE", text:"Неправильная языковая директория"}
    { key:"#TR_INVALID_LANGUAGE_MESSAGE", text:"В указанной папке языковые пакеты отсутствуют. Пожалуйста, проверьте записи журнала игры (log)."}
    { key:"#TR_BUTTON_OK", text:"Ок"}
    { key:"#TR_CONFIG_IRONWILL", text:"Режим Ironwill — сохранение только при выходе в главное меню (блокирует Save, Ctrl+S, автосейв, быстрый сейв/загрузку)"}
    { key:"#TR_CONFIG_UNLOCK_ALL_CAMPAIGNS", text:"Открыть все периоды кампании в Family History"}
    { key:"#ironwill_briefing_label", text:"Ironwill"}
    { key:"#ironwill_save_blocked", text:"Ironwill: сохранение только при выходе в меню"}
    { key:"#ironwill_load_blocked", text:"Ironwill: загрузка только из главного меню (Continue)"}
    { key:"#ironwill_save_failed", text:"Не удалось записать Ironwill-чекпоинт — остаёмся в городе"}
    { key:"#TR_BUTTON_CANCEL", text:"Отмена"}
    { key:"#TR_BUTTON_RESET_DEFAULTS", text:"По умолчанию"}
    { key:"#TR_BUTTON_CONFIGURE_HOTKEYS", text:"Горячие клавиши"}
    { key:"#TR_CONFIG_TITLE", text:"Настройки Ozzy"}
    { key:"#TR_CONFIG_LANGUAGE_LABEL", text:"Язык:"}
    { key:"#TR_CONFIG_LANGUAGE_DEFAULT", text:"(по умолчанию)"}
    { key:"#TR_CONFIG_PAGE_LABEL", text:"Страница"}
    { key:"#TR_CONFIG_HEADER_UI_CHANGES", text:"Изменения пользовательского интерфейса"}
    { key:"#TR_CONFIG_HEADER_GAMEPLAY_CHANGES", text:"Изменения игрового процесса"}
    { key:"#TR_CONFIG_HEADER_GODS_CHANGES", text:"Изменения логики богов"}
    { key:"#TR_CONFIG_HEADER_BUILDING_CHANGES", text:"Изменения логики зданий"}
    { key:"#TR_CONFIG_HEADER_RESOURCE_CHANGES", text:"Изменения логики ресурсов"}
    { key:"#TR_CONFIG_HEADER_INTERFACE", text:"Интерфейс"}
    { key:"#TR_CONFIG_HEADER_MAP_VIEW", text:"Камера и карта"}
    { key:"#TR_CONFIG_HEADER_GRAPHICS_SOUND", text:"Графика и звук"}
    { key:"#TR_CONFIG_HEADER_GAME_OPTIONS", text:"Параметры игры"}
    { key:"#TR_CONFIG_HEADER_FIXES", text:"Исправления и оригинал"}
    { key:"#TR_CONFIG_HEADER_CITY", text:"Город и население"}
    { key:"#TR_CONFIG_HEADER_SERVICES", text:"Службы и религия"}
    { key:"#TR_CONFIG_HEADER_INDUSTRY", text:"Фермы и производство"}
    { key:"#TR_CONFIG_HEADER_STORAGE_TRADE", text:"Склады и торговля"}
    { key:"#TR_CONFIG_HEADER_WALKERS_BUILDINGS", text:"Горожане и здания"}
    { key:"#TR_CONFIG_HEADER_MILITARY_DISASTERS", text:"Армия и бедствия"}
    { key:"#TR_CONFIG_HEADER_NEW_FEATURES", text:"Новые возможности"}
    { key:"#TR_CONFIG_HEADER_OTHER_CHANGES", text:"Прочее"}
    { key:"#TR_CONFIG_SHOW_INTRO_VIDEO", text:"Проигрывать вступительные видеоролики"}
    { key:"#TR_CONFIG_SIDEBAR_INFO", text:"Дополнительная информация на панели управления"}
    { key:"#TR_CONFIG_SMOOTH_SCROLLING", text:"Включить плавную прокрутку карты"}
    { key:"#TR_CONFIG_SMOOTH_ZOOM", text:"Включить плавный зум"}
    { key:"#TR_CONFIG_VISUAL_FEEDBACK_ON_DELETE", text:"Улучшить наглядность очистки земли"}
    { key:"#TR_CONFIG_ALLOW_CYCLING_TEMPLES", text:"Разрешить строительство каждого храма по очереди"}
    { key:"#TR_CONFIG_SHOW_WATER_STRUCTURE_RANGE", text:"Отображать область водоснабжения при строительстве зданий водоснабжения"}
    { key:"#TR_CONFIG_SHOW_BUILDING_ROAD_ACCESS", text:"Показывать клетку дорожного доступа здания при размещении и наведении"}
    { key:"#TR_CONFIG_SHOW_DELIVERY_PATHS", text:"Показывать недавние пути доставки при зажатом Alt над амбаром или охотничьей ложей"}
    { key:"#delivery_path_no_road", text:"Нет доступа к дороге — доставка невозможна"}
    { key:"#delivery_path_understaffed", text:"Нет принимающего склада — нехватка рабочих"}
    { key:"#delivery_path_no_destination", text:"Нет принимающего назначения для этого товара"}
    { key:"#delivery_path_no_route", text:"Назначение есть, но нет пути по дорогам"}
    { key:"#TR_CONFIG_SHOW_CONSTRUCTION_SIZE", text:"Отображать размер здания при строительстве с зажатой клавишей мыши"}
    { key:"#TR_CONFIG_PAUSE_SIM_WHILE_BUILDING", text:"Ставить симуляцию на паузу при размещении зданий"}
    { key:"#TR_CONFIG_SHOW_CURRENT_SELECT_TILE", text:"Показывать тайл под курсором на карте"}
    { key:"#TR_CONFIG_SHOW_INPUT_NEAR_CURSOR", text:"Показывать нажатые клавиши и кнопки мыши рядом с курсором"}
    { key:"#TR_CONFIG_ROAD_PREVIEW_IN_MAP_ORDER", text:"Превью дороги в общем порядке отрисовки карты"}
    { key:"#TR_CONFIG_FIX_IMMIGRATION_BUG", text:"Исправлять ошибку иммиграции на 'Очень сложной' сложности игры"}
    { key:"#TR_CONFIG_FIX_100_YEAR_GHOSTS", text:"Исправлять ошибку '100-летних призраков' населения"}
    { key:"#TR_CONFIG_FIX_EDITOR_EVENTS", text:"Исправлять запросы Императора и время выживания в польз. миссиях"}
    { key:"#TR_CONFIG_DRAW_WALKER_WAYPOINTS", text:"Отображать маршрут ходоков по правому щелчку на здании"}
    { key:"#TR_CONFIG_ZOOM_STEPPED", text:"Включить функцию зума (возможно замедление)"}
    { key:"#TR_CONFIG_HOUSE_INTERIOR", text:"Показывать интерьер объединённых домов под курсором"}
    { key:"#TR_CONFIG_COMPLETE_RATING_COLUMNS", text:"Исправить незавершенные колонны рейтинга"}
    { key:"#TR_CONFIG_GRANDFESTIVAL", text:"Великий фестиваль разрешает дополнительное благословение от божества"}
    { key:"#TR_CONFIG_GLOBAL_LABOUR", text:"Включить глобальный пул работников"}
    { key:"#TR_CONFIG_NOBLES_DONT_PROVIDE_LABOR", text:"Богатые дома (усадьбы и выше) не дают работников"}
    { key:"#TR_CONFIG_RETIRE_AT_60", text:"Изменить возраст выхода на пенсию с 50 до 60 лет"}
    { key:"#TR_CONFIG_FIXED_WORKERS", text:"Фиксированный пул работников — 38% простолюдинов"}
    { key:"#workers_staffing_tooltip", text:"%d / %d работников"}
    { key:"#TR_CONFIG_EXTRA_FORTS", text:"Разрешить строительство 4-х дополнительных фортов"}
    { key:"#TR_CONFIG_WOLVES_BLOCK", text:"Запретить строительство около волков"}
    { key:"#TR_CONFIG_DYNAMIC_GRANARIES", text:"Блокировать тупиковые выходы из амбара"}
    { key:"#TR_CONFIG_MORE_STOCKPILE", text:"Дома запасают больше товаров с рынка"}
    { key:"#TR_CONFIG_NO_BUYER_DISTRIBUTION", text:"Закупщицы с рынка не продают товары"}
    { key:"#TR_CONFIG_CH_WORK_CAMP_ONE_WORKER_PER_MONTH", text:"Трудовой лагерь отправляет одного рабочего в месяц"}
    { key:"#TR_CONFIG_CH_WORK_CAMP_DESTINATION_AT_SPAWN", text:"Рабочие трудового лагеря сразу получают ферму или монумент при выходе из лагеря"}
    { key:"#TR_CONFIG_CH_WORK_CAMP_DISTANCE_SCALED_FARM_WORKERS", text:"Число рабочих на ферме зависит от расстояния до трудового лагеря (от 2 до 10)"}
    { key:"#TR_CONFIG_IMMEDIATELY_DELETE_BUILDINGS", text:"Мгновенное разрушение зданий"}
    { key:"#TR_CONFIG_GETTING_GRANARIES_GO_OFFROAD", text:"Тележки в амбар могут покидать дорогу"}
    { key:"#TR_CONFIG_GRANARIES_GET_DOUBLE", text:"Удвоить вместимость тележек распределяющих еду между амбарами"}
    { key:"#TR_CONFIG_BAZAAR_MULTI_BUYERS", text:"Базар может отправлять двух закупщиков сразу (еда + товары)"}
    { key:"#TR_CONFIG_BAZAAR_BUYER_SPAWN_TIMER", text:"Закупщики базара по таймеру labor spawn вместо оригинального day%8 (не как в Pharaoh)"}
    { key:"#TR_CONFIG_BAZAAR_DEMAND_FROM_TRADER", text:"Спрос базара на товары только при визите продавца, вместо оригинального скана домов в радиусе 10 (не как в Pharaoh)"}
    { key:"#TR_CONFIG_MARKET_DISTRIBUTE_REMAKE", text:"Раздача базара-ремейк: один тип еды за визит, заполнение по food_storage_multiplier (не как в оригинале)"}
    { key:"#TR_CONFIG_LIBRARY_SERVICE_CAP", text:"Библиотека-ремейк: библиотекарь обслуживает не больше max_service жителей за обход и только дома у дороги (не как в оригинале)"}
    { key:"#TR_CONFIG_DENTIST_SERVICE_CAP", text:"Дантист-ремейк: дантист обслуживает не больше max_serve_clients жителей в месяц и обновляет только дома с покрытием ниже половины (не как в оригинале)"}
    { key:"#TR_CONFIG_DENTIST_TOOTHACHE", text:"Дантист-ремейк: у знати болят зубы, дантисты сами находят и лечат дома знати (не как в оригинале)"}
    { key:"#TR_CONFIG_PHYSICIAN_SERVICE_CAP", text:"Врач-ремейк: обслуживает не больше max_serve_clients жителей в месяц, обновляет только дома с покрытием ниже половины и повышает здоровье дома вместо снижения риска малярии (не как в оригинале)"}
    { key:"#TR_CONFIG_APOTHECARY_REMAKE", text:"Аптекарь-ремейк: травник поднимает здоровье домов до 50 и снижает риск малярии на 30 (не как в оригинале)"}
    { key:"#TR_CONFIG_MORTUARY_SERVICE_CAP", text:"Морг-ремейк: эмбальмер обслуживает не больше max_serve_clients жителей в месяц и обновляет только дома с покрытием ниже половины (не как в оригинале)"}
    { key:"#TR_CONFIG_MORTUARY_LINEN_UPKEEP", text:"Морг-ремейк: работающий морг ещё и тратит лён каждый месяц (не как в оригинале)"}
    { key:"#TR_CONFIG_MORTUARY_MOTHBALLED_LINEN", text:"Морг-ремейк: эмбальмеры не выходят, пока лён законсервирован (не как в оригинале)"}
    { key:"#TR_CONFIG_FORT_ROTATION", text:"Форт-ремейк: клавиша поворота переставляет плац вокруг форта (не как в оригинале)"}
    { key:"#TR_CONFIG_FORT_REFUND_CARRY_TROOPS", text:"Форт-ремейк: снос форта возвращает войска, перенесённые из прошлой миссии (не как в оригинале)"}
    { key:"#TR_CONFIG_STATUE_VARIANTS", text:"Статуи-ремейк: случайный вид при выборе, отдельные клавиши поворота и вида, дополнительные виды статуй (не как в оригинале)"}
    { key:"#TR_CONFIG_GUILD_STATUE_SERVICE", text:"Гильдии-ремейк: свободные рабочие гильдий ухаживают за статуями (не как в оригинале)"}
    { key:"#TR_CONFIG_MASTABA_CLAY_DELIVERY", text:"Мастаба-ремейк: рабочие возят на санях и глину из квот brick-фаз (в оригинале на памятник везли только кирпичи)"}
    { key:"#TR_CONFIG_RECRUIT_NEAREST_FORT", text:"Казармы-ремейк: рекрут идёт в ближайший форт, а не сначала к колесничим, потом к пехоте, потом к лучникам (не как в оригинале)"}
    { key:"#TR_CONFIG_DOCK_SMART_ROUTING", text:"Умный выбор причала: по заказам/товарам и смена на лучший свободный (не как в оригинале)"}
    { key:"#TR_CONFIG_SLED_PULLERS_FLEE", text:"Тянущие сани бросают их и убегают к выходу с карты, если рядом враги; сани остаются на месте (не как в оригинале)"}
    { key:"#TR_CONFIG_SLED_RETURN_EMPTY", text:"Разгрузившись у памятника, рабочие тянут пустые сани обратно на склад, откуда их взяли (не как в оригинале)"}
    { key:"#TR_CONFIG_FOLLOWER_RUNAWAY", text:"Спутники убегают к выходу с карты, если лидер погиб (ослы каравана, разносчики; не как в оригинале)"}
    { key:"#TR_CONFIG_ROBBER_REMAKE", text:"Вор-ремейк: кража при появлении, всегда к дворцу, фоновые кражи из особняков (не как в оригинале)"}
    { key:"#TR_CONFIG_TOMB_ROBBER_REMAKE", text:"Расхититель гробниц-ремейк: месячный спавн, бегство/арест, фиксированный удар по рейтингу (не как в оригинале)"}
    { key:"#TR_CONFIG_POLICE_WEAPONS", text:"Полиция берёт оружие со складов, каждый констебль забирает одно (не как в оригинале)"}
    { key:"#TR_CONFIG_WALKER_PHRASES_REMAKE", text:"Фразы ходоков-ремейк: у каждого ходока свои реплики, говорят и солдаты с врагами (не как в оригинале)"}
    { key:"#TR_CONFIG_PROTESTOR_HUNT_NOBLES", text:"Протестующие охотятся на ноблей и их усадьбы (не как в оригинале)"}
    { key:"#TR_CONFIG_PLAGUED_CITIZEN_REMAKE", text:"Чумной горожанин-ремейк: по одному из каждого больного дома, лечится рядом с травником, труп исчезает (не как в оригинале)"}
    { key:"#TR_CONFIG_REMAKE_DISEASE", text:"Болезни-ремейк: чума убивает по жителю в день по охвату служб вместо OG рисков малярии и болезни домов (не как в оригинале)"}
    { key:"#TR_CONFIG_FISHING_BOAT_REMAKE", text:"Рыбацкая лодка-ремейк: быстрее с рабочими, половинный улов, липкие точки, мягкая потеря пристани (не как в оригинале)"}
    { key:"#TR_CONFIG_FERRY_REMAKE", text:"Паром-ремейк: пристань связывается с ближайшей соседней, а не с поставленной в паре (не как в оригинале)"}
    { key:"#TR_CONFIG_WOOD_CUTTER_SINGLE_GATHERER", text:"Лесорубы: один дровосек + любой TERRAIN_TREE (ремейк; в оригинале 1/2/3 по штату и только выросшие деревья)"}
    { key:"#TR_CONFIG_TRADER_CAPACITY_1600", text:"Большая вместимость торговцев (1600 за визит; не годовой лимит империи)"}
    { key:"#TR_CONFIG_TRADER_RANDOM_CAPACITY", text:"Случайная вместимость торгового каравана (от 100 до полной; в оригинале всегда полные 8 грузов)"}
    { key:"#TR_CONFIG_TRADER_PER_GOOD_1600", text:"New Era: до 1600 каждого товара за визит (не годовой лимит; не только общий мешок)"}
    { key:"#trader_capacity_per_good", text:"Вместимость (за товар)"}
    { key:"#TR_CONFIG_BAST_LION_RAID", text:"Гнев Бастет: набег львов из храмов/зоопарка (TEMP Enhanced)"}
    { key:"#TR_CONFIG_SETH_ASP_RAID", text:"Гнев Сета: набег змей из храмов, если нет роты для проклятия (TEMP Enhanced)"}
    { key:"#TR_CONFIG_PTAH_SCORPION_RAID", text:"Гнев Птаха: набег скорпионов из храмов, если нет промышленности (TEMP Enhanced)"}
    { key:"#TR_CONFIG_AUTO_RESOLVE_INVASIONS", text:"Автобой вторжений: враги ждут на входе, быстрая битва через 8 дней (стены/башни не считаются; фараон включён; не восстания)"}
    { key:"#TR_CONFIG_INVASION_BRIBE", text:"Откуп от вторжений: заплатить deben, чтобы чужая/фараонова армия ушла (не армия царства и не восстания)"}
    { key:"#invasion_bribe_button", text:"Откуп"}
    { key:"#invasion_bribe_cost_line", text:"Откуп: {cost} Db   В казне: {treasury}"}
    { key:"#TR_CONFIG_FLOOD_BASINS", text:"Enhanced: дамбы / бассейны на пойме (замкните контур — лучше урожай после разлива)"}
    { key:"#TR_CONFIG_FOOD_MILL", text:"Enhanced: разнообразие еды у базара + здание мельницы (арт-заглушка)"}
    { key:"#TR_CONFIG_INDUSTRY_OFFICE", text:"Enhanced: офис индустрии — mothball цехов в радиусе (папирус + писцы)"}
    { key:"#TR_CONFIG_LABOR_CATEGORY_SPLIT", text:"Enhanced: склады и доки отдельно от индустрии в советнике по труду"}
    { key:"#TR_CONFIG_WALKER_SPAWN_BOOST", text:"Enhanced: чаще выпускать служебных walkers (недокомплект менее жёсткий)"}
    { key:"#TR_CONFIG_WALKER_MOVE_BOOST", text:"Enhanced: быстрее граждане / короче ожидание телеги"}
    { key:"#TR_CONFIG_CITY_AMBIENT", text:"Enhanced: объёмный звук города (ближние здания, плавные переходы)"}
    { key:"#TR_CONFIG_FESTIVAL_CALENDAR", text:"Enhanced: сезонные календарные обряды (темы фестивалей)"}
    { key:"#TR_CONFIG_LOCAL_CULTS", text:"Enhanced: локальные культы через алтарь/оракул комплекса"}
    { key:"#labor_category_storage", text:"Склады и снабжение"}
    { key:"#labor_category_industry", text:"Индустрия"}
    { key:"#labor_category_industry_commerce", text:"Индустрия и торговля"}
    { key:"#labor_category_culture", text:"Культура"}
    { key:"#TR_CONFIG_HISTORICAL_ECONOMY", text:"Enhanced: историчная экономика — deben как мера ценности; часть зарплат из зерна амбаров"}
    { key:"#finance_deben_unit_of_account", text:"мера deben"}
    { key:"#finance_historical_economy_hint", text:"Deben — мера ценности (вес металла), не монеты. Часть труда оплачивается зерном из амбаров, если оно есть."}
    { key:"#finance_wages_paid_in_grain", text:"Зарплата зерном (экв. deben)"}
    { key:"#building_food_mill", text:"Мельница (врем.)"}
    { key:"#building_food_mill_info", text:"Склад еды для базаров. Фермы кормят амбары; на мельнице включите GET из амбара или склада. Базары предпочитают укомплектованную мельницу и могут взять несколько типов еды за визит. Арт временный (зелёные кубы)."}
    { key:"#building_industry_office", text:"Офис индустрии (врем.)"}
    { key:"#building_industry_office_info", text:"Писцы управляют соседней индустрией, пока есть папирус. Зелёные кубы — контур, пока нет арта."}
    { key:"#industry_office_managing", text:"Управляет цехами:"}
    { key:"#industry_office_needs_papyrus", text:"Нужен папирус"}
    { key:"#industry_office_needs_workers", text:"Нужны писцы (рабочие)"}
    { key:"#industry_office_inactive", text:"Офис неактивен"}
    { key:"#industry_office_working", text:"Разосланы распоряжения"}
    { key:"#industry_office_mothball_all", text:"Остановить все"}
    { key:"#industry_office_unmothball_all", text:"Возобновить все"}
    { key:"#food_mill_no_road_access", text:"У мельницы нет доступа к дороге. Рабочие не могут подвозить еду."}
    { key:"#food_mill_storing", text:"Хранится"}
    { key:"#food_mill_space_for", text:"Места на"}
    { key:"#food_mill_units", text:"ед."}
    { key:"#food_mill_quality_now", text:"Качество еды:"}
    { key:"#food_mill_variety_none", text:"нет (пусто)"}
    { key:"#food_mill_variety_bland", text:"Пресная"}
    { key:"#food_mill_variety_plain", text:"Простая"}
    { key:"#food_mill_variety_appetizing", text:"Аппетитная"}
    { key:"#food_mill_variety_tasty", text:"Вкусная"}
    { key:"#bazaar_desired_variety", text:"Желаемые типы еды:"}
    { key:"#bazaar_min_variety", text:"Мин. разнообразие мельницы:"}
    { key:"#bazaar_waiting_mill_variety", text:"Ждём разнообразия еды на мельнице."}

    { key:"#TR_CONFIG_ENHANCED_NILOMETER", text:"Enhanced: нилометр HUD (качество разлива, фаза, инфо поймы)"}
    { key:"#TR_CONFIG_ENHANCED_SHRINE_INFO", text:"Enhanced: текст описания святилища в окне осмотра"}
    { key:"#TR_CONFIG_SHRINE_HOUSE_ACCESS", text:"Святилища дают ближайшим домам доступ к религии без жрецов"}
    { key:"#flood_phase_imminent", text:"Разлив скоро"}
    { key:"#flood_phase_flooding", text:"Разлив"}
    { key:"#flood_phase_inundated", text:"Затоплено"}
    { key:"#flood_phase_contracting", text:"Вода спадает"}
    { key:"#flood_phase_resting", text:"Пауза разлива"}
    { key:"#flood_phase_farmable", text:"Пойма доступна"}
    { key:"#nilometer_last_prefix", text:"Прошлый разлив:"}
    { key:"#nilometer_hud_tooltip", text:"Нилометр — прогноз следующего разлива и текущая фаза поймы"}
    { key:"#building_dike", text:"Дамба"}
    { key:"#building_dike_info", text:"Земляной вал для ирригации бассейнов на пойме. Замкните контур вокруг ферм — урожай после разлива будет выше."}
    { key:"#terrain_dike_sealed", text:"Замкнутый бассейн"}
    { key:"#terrain_dike_breached", text:"Рядом нет замкнутого бассейна — замкните контур вокруг пойменных ферм, чтобы удержать дар разлива."}
    { key:"#terrain_dike_tiles", text:"тайлов"}
    { key:"#terrain_dike_farms", text:"ферм"}
    { key:"#terrain_dike_bonus_hint", text:"Пока контур замкнут, плодородие и рост ферм выше."}
    { key:"#farm_in_flood_basin", text:"В пойменном бассейне — урожай после разлива выше, пока контур замкнут."}
    { key:"#cannot_demolish_flooded_farm", text:"Нельзя снести ферму, пока пойма под водой"}
    { key:"#monument_not_demolishable", text:"Монументы нельзя снести"}
    { key:"#overlay_flood_basin", text:"Пойменные бассейны"}
    { key:"#overlay_flood_basin_off", text:"Пойменные бассейны (Enhanced) выключены"}
    { key:"#overlay_flood_basin_open", text:"Открытая пойма — не в замкнутом бассейне"}
    { key:"#overlay_flood_basin_none", text:"Здесь нет пойменного бассейна"}
    { key:"#warning_auto_resolve_orders_blocked", text:"Нельзя вести роту на замороженную волну вторжения"}
    { key:"#warning_auto_resolve_queue_full", text:"Слишком много ожидающих вторжений — эта волна идёт боем на карте"}
    { key:"#follow_walker", text:"Следить за ходоком"}
    { key:"#stop_following", text:"Стоп"}
    { key:"#warning_follow_walker_lost", text:"Потерян след выбранного ходока"}
    { key:"#invasion_quick_battle_title", text:"Быстрая битва"}
    { key:"#invasion_quick_battle_hint", text:"Враги ждут у входа. Можно донабрать войска. Сразиться сейчас или ждать таймер."}
    { key:"#invasion_quick_battle_resolve", text:"Сразиться"}
    { key:"#invasion_quick_battle_wait", text:"Ждать"}
    { key:"#invasion_quick_battle_strength", text:"Ваши силы: {player}   Враг: {enemy}"}
    { key:"#invasion_quick_battle_days", text:"Битва через {days} дн."}
    { key:"#invasion_quick_battle_queue", text:"(в очереди: {n})"}
    { key:"#invasion_quick_battle_head", text:"Волна #{id} ({i}/{n})"}
    { key:"#invasion_quick_battle_none", text:"Нет ожидающей битвы"}
    { key:"#TR_CONFIG_TOWER_SENTRIES_GO_OFFROAD", text:"Башенные часовые не нуждаются в дороге"}
    { key:"#TR_CONFIG_FARMS_DELIVER_CLOSE", text:"Фермы и причалы доставляют еду только в близкорасположенные амбары"}
    { key:"#TR_CONFIG_FARM_HARVEST_FERTILITY", text:"Урожай на пойме масштабируется плодородием (ремейк; в оригинале только progress)"}
    { key:"#TR_CONFIG_FARM_MEADOW_HARVEST_RETRY", text:"Луговые фермы собирают урожай и в день 1 (ремейк; в оригинале только день 0)"}
    { key:"#TR_CONFIG_FARM_HARVEST_FERTILITY", text:"Урожай на пойме масштабируется плодородием (ремейк; в оригинале только progress)"}
    { key:"#TR_CONFIG_FARM_MEADOW_HARVEST_RETRY", text:"Луговые фермы собирают урожай и в день 1 (ремейк; в оригинале только день 0)"}
    { key:"#TR_CONFIG_DELIVER_ONLY_TO_ACCEPTING_GRANARIES", text:"Не доставлять еду в амбары с включенной доставкой"}
    { key:"#TR_CONFIG_ALL_HOUSES_MERGE", text:"Разрешить слияние всех домов"}
    { key:"#TR_CONFIG_RANDOM_COLLAPSES_TAKE_MONEY", text:"Вместо разрушения, разрушающаяся шахта заберет часть денег"}
    { key:"#TR_CONFIG_DISASTER_EVENTS_USE_AMOUNT", text:"Затопление глины / обвал золота ломают amount зданий из события"}
    { key:"#TR_CONFIG_MULTIPLE_BARRACKS", text:"Разрешить постройку нескольких казарм"}
    { key:"#TR_CONFIG_OG_ARCHITECT", text:"Оригинальный архитектор Pharaoh (вычитание урона, ремонт стен)"}
    { key:"#TR_CONFIG_OG_FIREMAN", text:"Оригинальный пожарный Pharaoh (вычитание риска огня, дальше видит пожары)"}
    { key:"#TR_CONFIG_OG_WAREHOUSEMAN", text:"Оригинальная тележка склада Pharaoh (объём забора, despawn без цели, quirk амбара)"}
    { key:"#TR_HOTKEY_TITLE", text:"Настройки горячих клавиш Ozzy"}
    { key:"#TR_HOTKEY_LABEL", text:"Основная"}
    { key:"#TR_HOTKEY_ALTERNATIVE_LABEL", text:"Альтернативная"}
    { key:"#TR_HOTKEY_HEADER_ARROWS", text:"Кнопки стрелок"}
    { key:"#TR_HOTKEY_HEADER_GLOBAL", text:"Глобальные горячие клавиши"}
    { key:"#TR_HOTKEY_HEADER_CITY", text:"Городские горячие клавиши"}
    { key:"#TR_HOTKEY_HEADER_ADVISORS", text:"Советники"}
    { key:"#TR_HOTKEY_HEADER_OVERLAYS", text:"Слои"}
    { key:"#TR_HOTKEY_HEADER_BOOKMARKS", text:"Закладки городской карты"}
    { key:"#TR_HOTKEY_HEADER_EDITOR", text:"Редактор"}
    { key:"#TR_HOTKEY_ARROW_UP", text:"Вверх"}
    { key:"#TR_HOTKEY_ARROW_DOWN", text:"Вниз"}
    { key:"#TR_HOTKEY_ARROW_LEFT", text:"Влево"}
    { key:"#TR_HOTKEY_ARROW_RIGHT", text:"Вправо"}
    { key:"#TR_HOTKEY_TOGGLE_FULLSCREEN", text:"Переключить на полный экран"}
    { key:"#TR_HOTKEY_CENTER_WINDOW", text:"Окно по центру"}
    { key:"#TR_HOTKEY_SAVE_SCREENSHOT", text:"Сохранить скриншот"}
    { key:"#TR_HOTKEY_SAVE_CITY_SCREENSHOT", text:"Сохранить скриншот всего города"}
    { key:"#TR_HOTKEY_LOAD_FILE", text:"Загрузить файл"}
    { key:"#TR_HOTKEY_SAVE_FILE", text:"Сохранить файл"}
    { key:"#TR_HOTKEY_QUICKSAVE", text:"Быстрое сохранение"}
    { key:"#TR_HOTKEY_QUICKLOAD", text:"Быстрая загрузка"}
    { key:"#quicksave_ok", text:"Сохранено"}
    { key:"#quickload_ok", text:"Загружено"}
    { key:"#quicksave_missing", text:"Нет быстрого сохранения"}
    { key:"#quicksave_failed", text:"Ошибка быстрого сохранения"}
    { key:"#quickload_failed", text:"Ошибка быстрой загрузки"}
    { key:"#dock_order_trade", text:"Торговать"}
    { key:"#dock_order_dont_trade", text:"Не торговать"}
    { key:"#dock_order_accept_all", text:"Принимать всё"}
    { key:"#dock_orders_hint", text:"Корабли швартуются здесь, только если хотя бы один их товар включён (Торговать)."}
    { key:"#dock_orders_closed", text:"Док не принимает товары — корабли сюда не швартуются."}
    { key:"#TR_HOTKEY_INCREASE_GAME_SPEED", text:"Увеличить скорость игры"}
    { key:"#TR_HOTKEY_DECREASE_GAME_SPEED", text:"Уменьшить скорость игры"}
    { key:"#TR_HOTKEY_TOGGLE_PAUSE", text:"Пауза"}
    { key:"#TR_GAME_PAUSED", text:"Игра на паузе (клавиша '{0}' для продолжения)"}
    { key:"#TR_HOTKEY_CYCLE_LEGION", text:"Следующий легион"}
    { key:"#TR_HOTKEY_ROTATE_MAP_LEFT", text:"Повернуть карту влево"}
    { key:"#TR_HOTKEY_ROTATE_MAP_RIGHT", text:"Повернуть карту вправо"}
    { key:"#TR_HOTKEY_ROTATE_MAP_NORTH", text:"Повернуть карту на север"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_LABOR", text:"Советник по труду"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_MILITARY", text:"Военный советник"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_IMPERIAL", text:"Советник по делам империи"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_RATINGS", text:"Советник по рейтингам"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_TRADE", text:"Торговый советник"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_POPULATION", text:"Советник по населению"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_HEALTH", text:"Советник по здоровью"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_EDUCATION", text:"Советник по образованию"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_ENTERTAINMENT", text:"Советник по развлечениям"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_RELIGION", text:"Советник по религии"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_FINANCIAL", text:"Финансовый советник"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_CHIEF", text:"Главный советник"}
    { key:"#TR_HOTKEY_SHOW_ADVISOR_MONUMENTS", text:"Советник по монументам"}
    { key:"#TR_HOTKEY_TOGGLE_OVERLAY", text:"Переключить текущий слой"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_WATER", text:"Включить слой водоснабжения"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_FIRE", text:"Включить слой риска пожара"}
    { key:"#TR_HOTKEY_TOGGLE_FLAT_BUILDINGS", text:"Плоский вид зданий"}
    { key: "#sidebar_flat_buildings", text: "Плоский вид" }
    { key: "#sidebar_flat_buildings_on", text: "Плоский вид: ВКЛ" }
    { key: "#TR_CONFIG_FLAT_BUILDINGS", text: "Плоский вид зданий (Shift+F) — схлопывать высокие здания, чтобы видеть дороги за ними" }
    { key: "#TR_TOOLTIP_FLAT_BUILDINGS", text: "Плоский вид зданий (Shift+F). Когда ВКЛ: Ctrl+ПКМ поднимает одно здание." }
    { key:"#TR_HOTKEY_SHOW_OVERLAY_DAMAGE", text:"Включить слой риска разрушения"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_CRIME", text:"Включить слой риска преступлений"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_PROBLEMS", text:"Слой проблем"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_TAX_INCOME", text:"Слой налогов"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_MALARIA_RISK", text:"Слой риска малярии"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_DISEASE", text:"Слой болезни"}
    { key:"#TR_HOTKEY_SHOW_OVERLAY_HIDE_CLIFFS", text:"Скрыть скалы"}
    { key: "#grain_stocks_none", text: "В этом доме нет запасов зерна" }
    { key: "#grain_stocks_low", text: "Этот дом скоро съест свои ограниченные запасы зерна" }
    { key: "#grain_stocks_medium", text: "У этого дома есть запасы зерна минимум на предстоящий месяц" }
    { key: "#grain_stocks_high", text: "У этого дома нет проблем с получением необходимого зерна" }
    { key: "#chickpeas_stocks_none", text: "В этом доме нет запасов нута" }
    { key: "#chickpeas_stocks_low", text: "Этот дом скоро съест свои ограниченные запасы нута" }
    { key: "#chickpeas_stocks_medium", text: "У этого дома есть запасы нута минимум на предстоящий месяц" }
    { key: "#chickpeas_stocks_high", text: "У этого дома нет проблем с получением необходимого нута" }
    { key: "#pomegranates_stocks_none", text: "В этом доме нет запасов гранатов" }
    { key: "#pomegranates_stocks_low", text: "Этот дом скоро съест свои ограниченные запасы гранатов" }
    { key: "#pomegranates_stocks_medium", text: "У этого дома есть запасы гранатов минимум на предстоящий месяц" }
    { key: "#pomegranates_stocks_high", text: "У этого дома нет проблем с получением необходимых гранатов" }
    { key: "#figs_stocks_none", text: "В этом доме нет запасов инжира" }
    { key: "#figs_stocks_low", text: "Этот дом скоро съест свои ограниченные запасы инжира" }
    { key: "#figs_stocks_medium", text: "У этого дома есть запасы инжира минимум на предстоящий месяц" }
    { key: "#figs_stocks_high", text: "У этого дома нет проблем с получением необходимого инжира" }
    { key: "#meat_stocks_none", text: "В этом доме нет запасов мяса" }
    { key: "#meat_stocks_low", text: "Этот дом скоро съест свои ограниченные запасы мяса" }
    { key: "#meat_stocks_medium", text: "У этого дома есть запасы мяса минимум на предстоящий месяц" }
    { key: "#meat_stocks_high", text: "У этого дома нет проблем с получением необходимого мяса" }
    { key: "#game_stocks_none", text: "В этом доме нет запасов дичи" }
    { key: "#game_stocks_low", text: "Этот дом скоро съест свои ограниченные запасы дичи" }
    { key: "#game_stocks_medium", text: "У этого дома есть запасы дичи минимум на предстоящий месяц" }
    { key: "#game_stocks_high", text: "У этого дома нет проблем с получением необходимой дичи" }
    { key: "#pottery_stocks_none", text: "В этом доме нет запасов керамики" }
    { key: "#pottery_stocks_low", text: "Этот дом скоро израсходует свои ограниченные запасы керамики" }
    { key: "#pottery_stocks_medium", text: "У этого дома есть запасы керамики минимум на предстоящий месяц" }
    { key: "#pottery_stocks_high", text: "У этого дома нет проблем с получением необходимой керамики" }
    { key: "#jewelry_stocks_none", text: "В этом доме нет запасов украшений" }
    { key: "#jewelry_stocks_low", text: "Этот дом скоро израсходует свои ограниченные запасы украшений" }
    { key: "#jewelry_stocks_medium", text: "У этого дома есть запасы украшений минимум на предстоящий месяц" }
    { key: "#jewelry_stocks_high", text: "У этого дома нет проблем с получением необходимых украшений" }
    { key: "#linen_stocks_none", text: "В этом доме нет запасов льна" }
    { key: "#linen_stocks_low", text: "Этот дом скоро израсходует свои ограниченные запасы льна" }
    { key: "#linen_stocks_medium", text: "У этого дома есть запасы льна минимум на предстоящий месяц" }
    { key: "#linen_stocks_high", text: "У этого дома нет проблем с получением необходимого льна" }
    { key: "#empty_housing_vacant", text: "В этом жилище никто не живёт" }
    { key: "#irrigation_none", text: "Эта земля не орошена" }
    { key: "#irrigation_low", text: "Эта земля слабо орошена" }
    { key: "#irrigation_medium", text: "Эта земля умеренно орошена" }
    { key: "#irrigation_high", text: "Эта земля хорошо орошена" }
    { key: "#overlay_water_crossings_ferry", text: "Паромная переправа" }
    { key: "#overlay_water_crossings_bridge", text: "Мост" }
    { key: "#overlay_city_defenses_structure", text: "Оборонительное сооружение" }
    { key: "#overlay_hide_cliffs_hint", text: "Скалы временно скрыты" }
    { key: "#overlay_grain", text: "Зерно" }
    { key: "#overlay_chickpeas", text: "Нут" }
    { key: "#overlay_pomegranates", text: "Гранаты" }
    { key: "#overlay_figs", text: "Инжир" }
    { key: "#overlay_meat", text: "Мясо" }
    { key: "#overlay_game", text: "Дичь" }
    { key: "#overlay_pottery", text: "Керамика" }
    { key: "#overlay_jewelry", text: "Украшения" }
    { key: "#overlay_linen", text: "Лён" }
    { key: "#overlay_beer", text: "Пиво" }
    { key: "#overlay_disease", text: "Болезнь" }
    { key: "#overlay_infected_housing", text: "Заражённые дома" }
    { key: "#overlay_malaria", text: "Малярия" }
    { key: "#overlay_water_crossings", text: "Переправы" }
    { key: "#overlay_empty_housing", text: "Пустые дома" }
    { key: "#overlay_irrigation", text: "Ирригация" }
    { key: "#overlay_city_defenses", text: "Оборона города" }
    { key: "#overlay_hide_cliffs", text: "Скрыть скалы" }
    { key:"#TR_HOTKEY_GO_TO_BOOKMARK_1", text:"Перейти к закладке 1"}
    { key:"#TR_HOTKEY_GO_TO_BOOKMARK_2", text:"Перейти к закладке 2"}
    { key:"#TR_HOTKEY_GO_TO_BOOKMARK_3", text:"Перейти к закладке 3"}
    { key:"#TR_HOTKEY_GO_TO_BOOKMARK_4", text:"Перейти к закладке 4"}
    { key:"#TR_HOTKEY_SET_BOOKMARK_1", text:"Назначить закладку 1"}
    { key:"#TR_HOTKEY_SET_BOOKMARK_2", text:"Назначить закладку 2"}
    { key:"#TR_HOTKEY_SET_BOOKMARK_3", text:"Назначить закладку 3"}
    { key:"#TR_HOTKEY_SET_BOOKMARK_4", text:"Назначить закладку 4"}
    { key:"#TR_HOTKEY_EDITOR_TOGGLE_BATTLE_INFO", text:"Информация боя"}
    { key:"#TR_HOTKEY_HEADER_MILITARY_ORDERS", text:"Военные приказы"}
    { key:"#TR_HOTKEY_LEGION_CHARGE", text:"Рота: атака (колесницы)"}
    { key:"#TR_HOTKEY_LEGION_RETURN_TO_FORT", text:"Рота: вернуться в форт"}
    { key:"#TR_HOTKEY_LEGION_HOLD_LOOSE", text:"Рота: свободный строй"}
    { key:"#TR_HOTKEY_LEGION_MOP_UP", text:"Рота: зачистка"}
    { key:"#TR_HOTKEY_LEGION_ENGAGE", text:"Рота: в бой"}
    { key:"#TR_HOTKEY_LEGION_TOGGLE_LAYOUT", text:"Рота: развернуть строй"}
    { key:"#TR_HOTKEY_LEGION_HOLD_TIGHT", text:"Рота: плотный строй"}
    { key:"#TR_HOTKEY_TRANSPORT_HOLD", text:"Транспорт: стоять на месте"}
    { key:"#TR_HOTKEY_TRANSPORT_EVADE", text:"Транспорт: уклоняться"}
    { key:"#TR_HOTKEY_TRANSPORT_TO_LEGION", text:"Транспорт: посадка или высадка войск"}
    { key:"#TR_HOTKEY_TRANSPORT_REPAIR", text:"Транспорт: ремонт"}
    { key:"#TR_HOTKEY_TRANSPORT_RETURN", text:"Транспорт: вернуться к причалу"}
    { key:"#TR_HOTKEY_WARSHIP_HOLD", text:"Боевой корабль: стоять на месте"}
    { key:"#TR_HOTKEY_WARSHIP_PATROL", text:"Боевой корабль: патруль"}
    { key:"#TR_HOTKEY_WARSHIP_HUNT", text:"Боевой корабль: охота"}
    { key:"#TR_HOTKEY_WARSHIP_REPAIR", text:"Боевой корабль: ремонт"}
    { key:"#TR_HOTKEY_WARSHIP_RETURN", text:"Боевой корабль: вернуться к причалу"}
    { key:"#TR_HOTKEY_EDIT_TITLE", text:"Нажмите клавишу"}
    { key:"#TR_HOTKEY_DUPLICATE_TITLE", text:"Клавиша уже используется"}
    { key:"#TR_HOTKEY_DUPLICATE_MESSAGE", text:"Эта клавиша уже назначена на «{0}»."}
    { key:"#TR_BUILDING_ROADBLOCK", text:"Дорожный блок"}
    { key:"#TR_BUILDING_ROADBLOCK_DESC", text:"Блокирует проход бесцельно бродящим ходокам"}
    { key:"#display_options_title", text:"Настройки дисплея"}
    { key:"#display_options_ui_scale", text:"Масштаб интерфейса"}
    { key:"#popup_dialog_quit", text:"Выход" }
    { key:"#popup_dialog_open_trade", text:"Открыть торговый путь" }
    { key:"#popup_dialog_send_goods", text:"Отправить товары?" }
    { key:"#popup_dialog_not_enough_goods", text:"Запрос фараона" }
    { key:"#popup_dialog_no_legions_available", text:"Запрос фараона" }
    { key:"#popup_dialog_no_legions_selected", text:"Запрос фараона" }
    { key:"#popup_dialog_send_troops", text:"Запрос фараона" }
    { key:"#popup_dialog_delete_fort", text:"Снос форта" }
    { key:"#popup_dialog_delete_bridge", text:"Снос моста" }
    { key:"#popup_dialog_quit_without_saving", text:"Выход" }
    { key:"#popup_dialog_map_file_missing", text:"Файл карты не найден" }
    { key:"#popup_dialog_save_too_old", text:"Это сохранение сделано старой версией игры и больше не загружается" }
    { key:"#popup_dialog_save_mods_differ", text:"Сохранение сделано с другими модами" }
    { key:"#exit_without_saving", text:"Выйти без сохранения?" }
    { key:"#popup_dialog_no_festival_square", text:"Фестиваль: Нет площади для фестивалей." }
    { key:"#popup_dialog_delete_dynasty", text:"Удалить династию?" }
    { key:"#popup_dialog_no_dynasty", text:"Нет династии" }
    { key:"#popup_dialog_no_player_name", text:"Введите имя семьи." }
    { key:"#replay_mission", text:"Повторить миссию" }
    { key:"#mission_won_culture_rating", text:"Финальный рейтинг культуры" }
    { key:"#mission_won_prosperity_rating", text:"Финальный рейтинг процветания" }
    { key:"#mission_won_kingdom_rating", text:"Финальный рейтинг королевства" }
    { key:"#mission_won_population", text:"Финальное население" }
    { key:"#mission_won_monument_rating", text:"Финальный рейтинг монументов" }
    { key:"#ui_gift_to_kingdome_window_title", text:"Отдать народу Египта"}
    { key:"#ui_unable_to_fulfill_request", text:"Невозможно выполнить запрос"}
    { key:"#ui_gift_time_since_last", text:"Время с последнего подарка"}
    { key:"#ui_gift_label_modest", text:"Скромный:"}
    { key:"#ui_gift_label_generous", text:"Щедрый:"}
    { key:"#ui_gift_label_lavish", text:"Роскошный:"}
    { key:"#ui_gift_dispatch_modest", text:"Отправить скромный подарок"}
    { key:"#ui_gift_dispatch_generous", text:"Отправить щедрый подарок"}
    { key:"#ui_gift_dispatch_lavish", text:"Отправить роскошный подарок"}
    { key:"#ui_gift_cannot_afford_savings", text:"У вас недостаточно личных сбережений, чтобы сделать подарок Египту. Попробуйте платить себе большую зарплату!"}
    { key:"#ui_mission_choice_prompt", text:"Кликните на город для управления "}
    { key:"#granary_info_title", text:"Зернохранилище" }
    { key:"#granary_no_road_access", text:"ПРЕДУПРЕЖДЕНИЕ: Это здание не примыкает к дороге" }
    { key:"#granary_kingdom_supplies_grain", text:"Это зернохранилище не нужно. Египет обеспечивает наш город всем зерном, которое ему нужно. Любая еда, которую мы производим, пойдёт прямо в любые склады со свободным местом." }
    { key:"#granary_storing", text:"Хранит" }
    { key:"#granary_space_for", text:"Место для" }
    { key:"#granary_units", text:"единиц." }
    { key:"#chief_overseer", text:"Главный надзиратель" }
    { key:"#chief_adv_sentiment", text:"Настроение города" }
    { key:"#chief_adv_migration", text:"Миграция" }
    { key:"#chief_adv_workers", text:"Занятость" }
    { key:"#chief_adv_foodstocks", text:"Запасы еды" }
    { key:"#chief_adv_foodconsumption", text:"Производство еды" }
    { key:"#chief_adv_health", text:"Здоровье" }
    { key:"#chief_adv_religion", text:"Религия" }
    { key:"#chief_adv_finance", text:"Финансы" }
    { key:"#chief_adv_crime", text:"Преступность" }
    { key:"#chief_adv_military", text:"Военные" }
    { key:"#chief_adv_kingdom", text:"Королевство" }
    { key:"#chief_adv_nilometr", text:"Нилометр" }
    { key:"#trade_overseer", text:"Надзиратель торговли" }
    { key:"#building_have_no_access", text:"ПРЕДУПРЕЖДЕНИЕ: Это здание не примыкает к дороге" }
    { key:"#bazaar_info_title", text:"Базар" }
    { key:"#well_info_title", text:"Колодец" }
    { key:"#well_info_necessary", text: "Граждане без доставки чистой воды могут брать воду из колодцев, но районы с колодезной водой не самые здоровые или наиболее желанные места для жизни." }
    { key:"#well_info_unneeded_fountain", text: "Этот колодец не нужен. Все дома, которые он обслуживает, получают доставки от водоснабжения." }
    { key:"#well_info_unneeded_no_houses", text: "Вода этого колодца идёт впустую, так как в его зоне обслуживания нет домов." }
    { key:"#visit_rating_advisor", text:"Посетить вашего надзирателя рейтингов?" }
    { key:"#tax_rate_of", text:"Налоговая ставка" }
    { key:"#palace_vaults_hold", text:"Хранилища содержат" }
    { key:"#debens", text:"Дебенов" }
    { key:"#building_no_road_access", text:"ПРЕДУПРЕЖДЕНИЕ: Это здание не примыкает к дороге" }
    { key:"#needs_water_access", text:"Этой пивоварне нужен доступ к воде" }
    { key:"#brewery_needs_water", text:"Пивоварне нужна вода, прежде чем она сможет варить пиво" }
    { key:"#building_no_people_in_city", text:"В городе нет людей!" }
    { key:"#building_no_workers_nearby", text:"Поблизости не живут рабочие" }
    { key:"#building_labor_could_shift", text:"Надзиратель работников мог бы сместить немного рабочей силы" }
    { key:"#building_poor_worker_access", text:"ПРЕДУПРЕЖДЕНИЕ: Плохой доступ к рабочим" }
    { key:"#hunting_lodge", text:"Охотничий домик" }
    { key:"#hunting_lodge_info", text:"Охотники, базирующиеся здесь, выслеживают и охотятся на местную дикую природу. Охотничий домик затем распределяет дичь по местным складам или зернохранилищам." }
    { key:"#hunting_lodge_production_is", text:"Производство" }
    { key:"#hunting_lodge_complete", text:"завершено." }
    { key:"#hunting_lodge_mothballed", text:"Надзиратель торговли постановил, что охота должна прекратиться." }
    { key:"#hunting_lodge_no_workers", text:"В этом домике нет рабочих. Охота отменена." }
    { key:"#hunting_lodge_workers_full", text:"В этом домике есть все нужные рабочие. Охотники преследуют каждое стадо, которое могут найти." }
    { key:"#hunting_lodge_workers_below_max", text:"Этот домик работает ниже максимальной мощности. Сбор еды будет медленнее в результате." }
    { key:"#hunting_lodge_workers_understaffed", text:"Этот домик недоукомплектован, и ему требуется больше времени для сбора мяса, чем должно." }
    { key:"#hunting_lodge_workers_few", text:"Здесь работает очень мало людей. Сбор мяса действительно медленный." }
    { key:"#hunting_lodge_workers_hardly", text:"С едва ли какими-то охотниками, работающими здесь, животные-жертвы резвятся беспрепятственно. Это может быть очень голодный сухой сезон..." }
    { key:"#hunting_lodge_hunters_seeking", text:"Охотники этого домика вышли искать добычу." }
    { key:"#hunting_lodge_too_far", text:"Мясу требуется слишком много времени, чтобы вернуться к домику. Попробуйте поместить его ближе к дикой природе." }
    { key:"#hunting_lodge_stored_meat", text:"Сохранённое мясо," }
    { key:"#gardens_describe", text:"Этот приятный участок даёт гражданам облегчение от шума, жары и грязи города с прохладным оазисом зелёного пространства. Каждый хочет сад по соседству." }
    { key:"#popup_dialog_proceed", text:"Продолжить?" }
	{ key:"#TR_CONFIG_HEADER_LANGUAGES", lang:"en", text: "Язык игры"}

    {key: "#mission2_store_figs", text:"Постройте зернохранилище и заполните его инжиром"}

    { key: "#mission4_goal_spacious_apartment", text: "1/4 Развейте дом до Просторной квартиры (еда, вода, керамика, развлечения)" }
    { key: "#mission4_goal_reed_gatherer", text: "2/4 Постройте сборщика тростника у болот" }
    { key: "#mission4_goal_papyrus_maker", text: "2/4 Постройте мастерскую папируса и снабдите её тростником" }
    { key: "#mission4_goal_scribal_school", text: "2/4 Постройте школу писцов, затем накопите 100 папируса на складе" }
    { key: "#mission4_goal_store_papyrus", text: "2/4 Накопите 100 папируса на складе — откроется торговля" }
    { key: "#mission4_goal_import_bricks", text: "3/4 Перваджт (300 дб) только продаёт кирпичи — импортируйте 100. Нехен (550) покупает папирус" }
    { key: "#mission4_goal_build_mastaba", text: "4/4 Постройте гильдию каменщиков и разместите малую мастабу" }
    { key: "#mission4_goal_export_papyrus", text: "Откройте Нехен (550 дб), экспортируйте папирус, затем рейтинги (1500 / 15 / 20 / 9 / 40)" }

    { key: "#mission5_goal_food", text: "1/6 Постройте охотничью заимку, зернохранилище и базар — еда только с охоты и из импорта" }
    { key: "#mission5_goal_water", text: "1/6 Добавьте водоснабжение, пожарную, архитектора и полицию — суровый пустынный климат" }
    { key: "#mission5_goal_mines", text: "2/6 Постройте медный и рудник драгоценных камней и склад" }
    { key: "#mission5_goal_stock_copper", text: "2/6 Накопите 5 меди на складе — фараон попросит к 8-му месяцу 0-го года" }
    { key: "#mission5_goal_military_industry", text: "3/6 Постройте оружейника и вербовщика — до набегов ливийцев во 2-м году" }
    { key: "#mission5_goal_fort", text: "3/6 Постройте крепость (пехота или лучники) — набеги с 7-го месяца 2-го года (9, затем 16, затем 24)" }
    { key: "#mission5_goal_gems_trade", text: "4/6 Откройте Нубт (850 дб) или Тинис (800 дб) для еды; накопите 15 камней к 4-му месяцу 2-го года" }
    { key: "#mission5_goal_deben", text: "5/6 Держите 885 дебенов в казне — фараон попросит к 8-му месяцу 2-го года" }
    { key: "#mission5_goal_weapons", text: "5/6 Производите оружие — фараон попросит 11 единиц к 3-му месяцу 7-го года" }
    { key: "#mission5_goal_win", text: "6/6 Достигните целей: 2000 жителей, 15 процветания, 70 королевства; повышайте жильё развлечениями" }

    {key: "#lacks_access_primitive_water", text: "Этот дом скоро деградирует, так как ему не хватает доступа даже к самому примитивному источнику воды."}

    { key: "#immigrant_im_new_here", text: "Я здесь новенький. Интересно, что город предложит такому человеку, как я." }
    { key: "#immigrant_heard_there_is_a_job_here", text: "Я слышал, здесь есть работа для любого, кто её хочет." }
    { key: "#immigrant_city_has_plenty_of_food", text: "Люди говорят, что в этом городе много еды на всех." }
    { key: "#immigrant_disease_risk", text: "На улицах хворь? Я надеялся, что город здоровее." }
    { key: "#immigrant_city_have_no_army", text: "Нет фортов? Я ушёл от опасности — или так казалось." }
    { key: "#immigrant_need_workers", text: "Столько пустых мастерских. Хорошо — значит, будет работа." }
    { key: "#immigrant_gods_are_angry", text: "Даже боги беспокойны. Плохая примета для пришельца." }
    { key: "#immigrant_city_is_bad", text: "Милость фараона тонка. Не в тот ли город я пришёл?" }
    { key: "#immigrant_much_unemployment", text: "Толпы праздных. Останется ли место и для меня?" }
    { key: "#immigrant_low_entertainment", text: "Праздников давно не было. Скучная встреча для новоприбывших." }
    { key: "#immigrant_city_is_good", text: "Похоже, здесь можно начать заново!" }
    { key: "#immigrant_city_is_amazing", text: "Какой город! Рад, что решился на этот путь." }
    { key: "#immigration_people_wont_come", text: "Люди не хотят приходить в ваш город" }

    { key: "#emigrant_no_job_in_city", text: "Я не могу найти здесь работу. Я буду искать в другом месте." }
    { key: "#emigrant_no_food_in_city", text: "Здесь недостаточно еды, чтобы мне есть. Я уезжаю из этой пустыни!" }
    { key: "#emigrant_tax_too_high", text: "Налоги здесь слишком высоки. Я удивлён, что меня не обложили налогом за отъезд." }
    { key: "#emigrant_salary_too_low", text: "Я не могу жить на то, что мне здесь платят." }
    { key: "#emigrant_no_house_for_me", text: "Дома, которые я видел, переполнены людьми. Я не могу остаться здесь без места для жизни." }
    { key: "#emigrant_disease_risk", text: "Тут пахнет болезнью. Не стану ждать чумы." }
    { key: "#emigrant_city_have_no_army", text: "Нет фортов? Один набег — и от нас ничего не останется. Ухожу." }
    { key: "#emigrant_need_workers", text: "Кричат, что нужны рабочие, а мне работы нет. Пора уезжать." }
    { key: "#emigrant_gods_are_angry", text: "Боги в ярости. Лучше помолюсь где-нибудь безопаснее." }
    { key: "#emigrant_city_is_bad", text: "Имя этого города — грязь. Не хочу делить с ним репутацию." }
    { key: "#emigrant_low_entertainment", text: "Праздников давно не было. Даже дорога из города веселее." }
    { key: "#emigrant_city_is_good", text: "Город неплохой — для кого-то другого. Моя телега уже собрана." }
    { key: "#emigrant_city_is_amazing", text: "Говорят, город чудесный. Мне всё равно мало, чтобы остаться." }

    { key: "#trader_city_not_trades", text: "Наш долгий и опасный путь сюда был напрасным! Этот город не будет торговать." }
    { key: "#trader_buy_for_less_sell_for_more", text: "Покупай дёшево, продавай дорого. Это мой девиз!" }
    { key: "#trader_its_my_life", text: "Торговая жизнь для меня!" }
    { key: "#trader_i_ll_be_a_hero", text: "Я буду героем, когда привезу эти товары обратно на свою родину." }
    { key: "#trader_you_talk_a_fine_bargain", text: "Вы торгуетесь мастерски, мой друг. Я едва отобью свои расходы." }

    { key: "#donkey_cicero_breathe", text: "Пока дышу — надеюсь. И пока тащу горшки — тоже." }
    { key: "#donkey_cicero_books", text: "Комната без книг — как тело без души. Караван без зерна — ещё хуже." }
    { key: "#donkey_cicero_garden", text: "Есть сад и библиотека — есть всё нужное. У меня есть седло. Почти то же." }
    { key: "#donkey_cicero_gratitude", text: "Благодарность — мать всех добродетелей. Морковка тоже не помешает." }
    { key: "#donkey_cicero_friendship", text: "Дружба умножает радость и смягчает горе. Как и шаг медленнее ведущего торговца." }
    { key: "#donkey_cicero_money", text: "Нет ничего столь прочного, чего не разрушили бы деньги. Спросите мои потёртости от седла." }
    { key: "#donkey_cicero_memory", text: "Жизнь мёртвых хранится в памяти живых. Я до сих пор помню тот оазис." }
    { key: "#donkey_cicero_moderation", text: "Не впадай в крайности — пусть мера будет твоим проводником. Особенно в весе груза." }
    { key: "#donkey_cicero_mistakes", text: "Ошибаться может всякий, но только глупец упорствует в заблуждении. Я свернул не туда. Один раз." }
    { key: "#donkey_cicero_history", text: "Не знать, что было до твоего рождения, — значит навсегда остаться ребёнком. Или ослом. Погодите." }
    { key: "#donkey_cicero_laws", text: "В дни войны законы молчат. Ослы — нет. И-а." }
    { key: "#donkey_cicero_not_alone", text: "Мы рождены не только для себя. Очевидно. Я рождён для этого вьюка." }
    { key: "#donkey_cicero_meta", text: "Меня зовут вьючным животным, а я цитирую Цицерона. Кто тут философ?" }
    { key: "#donkey_cicero_runaway", text: "Бегу — значит существую. Цицерон бы понял. Наверное." }

    { key: "#flotsam_plato_unexamined", text: "Непроверенная жизнь не стоит того, чтобы жить. Непроверенное течение — вот как я здесь оказался." }
    { key: "#flotsam_plato_cave", text: "Узники в пещере видят лишь тени. Я вижу берег — вверх ногами." }
    { key: "#flotsam_plato_wise", text: "Мудрецы говорят, потому что им есть что сказать. Бревно просто плывёт." }
    { key: "#flotsam_plato_courage", text: "Мужество — знать, чего не бояться. Я не боюсь Нила. Я — от Нила." }
    { key: "#flotsam_plato_knowledge", text: "Знание по принуждению не удерживается. Груз, похоже, тоже." }
    { key: "#flotsam_plato_opinion", text: "Мнение — между знанием и невежеством. Я — между кораблём и берегом." }
    { key: "#flotsam_plato_love", text: "От прикосновения любви все становятся поэтами. От рифа — сплавом." }
    { key: "#flotsam_plato_justice", text: "Справедливость сначала живёт в сердцах граждан. Ещё помогает пробка." }
    { key: "#flotsam_plato_music", text: "Музыка даёт душу вселенной. Нил даёт мне цель, которую я не выбирал." }
    { key: "#flotsam_plato_ignorance", text: "Невежество — корень всякого зла. И плохая конопатка тоже." }
    { key: "#flotsam_plato_excess", text: "Избыток ведёт к обратному. Спросите у этой бочки." }
    { key: "#flotsam_plato_war", text: "Только мёртвые видели конец войны. Остальные видели конец корпуса." }
    { key: "#flotsam_plato_meta", text: "Меня зовут обломком, а я цитирую Платона. Кто тут философ?" }

    { key: "#frog_joke_ribbit", text: "Ква. Это всё. Нет, стоп — ещё ваш дом теперь мой." }
    { key: "#frog_joke_plague", text: "Они зовут это чумой. Я зову это семейной встречей." }
    { key: "#frog_joke_pad", text: "Я просил кувшинку. Дали саманный кирпич. Почти то же." }
    { key: "#frog_joke_pharaoh", text: "Фараон говорит: прыгай. Шутка на нём — я и так прыгаю." }
    { key: "#frog_joke_flies", text: "Что лягушки заказывают на базаре? Всё, что их жужжит." }
    { key: "#frog_joke_happy", text: "Почему лягушки счастливы? Едят всё, что их бесит. Дважды." }
    { key: "#frog_joke_croak", text: "Я пришёл квакать и жевать мух. А мухи кончились." }
    { key: "#frog_joke_swarm", text: "Одна лягушка — мило. Десять — собрание. Двадцать — политика." }
    { key: "#frog_joke_happiness", text: "Счастье города упало. Пожалуйста." }
    { key: "#frog_joke_nile", text: "Нил поднимается. И я тоже. В основном на вашем пороге." }
    { key: "#frog_joke_amphibious", text: "Земноводный — и суша, и вода. Ваша кладовая подходит под оба." }
    { key: "#frog_joke_meta", text: "Я библейское знамение со стендапом. Ква." }

    { key: "#recruiter_disease_in_city", text: "Я вижу больных людей повсюду. Может вспыхнуть чума!" }
    { key: "#recruiter_no_food_in_city", text: "Я голодаю. Я предпочёл бы искать еду, а не работников. " }
    { key: "#recruiter_city_not_safety", text: "Городская оборона настолько слаба, что скоро я мог бы заполнять вакансии иностранцами вместо египтян." }
    { key: "#recruiter_need_workers", text: "Без доступных работников моя работа невозможна." }
    { key: "#recruiter_gods_are_angry", text: "Я надеюсь, боги не развяжут свою ярость. Нам нужно уделять им больше внимания." }
    { key: "#recruiter_enemies_attack", text: "Враги могут атаковать в любое время. Наша репутация низкая, и никто нас не уважает." }
    { key: "#recruiter_i_looking_for_the_workers", text: "С таким количеством способных людей без работы моя работа должна быть лёгкой." }
    { key: "#recruiter_boring", text: "Здесь скучно. Я бы хотел нанять больше артистов." }
    { key: "#recruiter_living_here", text: "Я не против жить здесь. Всё могло быть, конечно, хуже." }
    { key: "#recruiter_city_is_amazing", text: "Этот город лучший!" }
    { key: "#recruiter_i_want_to_leave_city", text: "Я самый популярный человек в городе. Многим людям нужна работа." }
    { key: "#recruiter_much_unemployments", text: "Мой список вакансий огромен, и я не могу найти ни одного работника, чтобы заполнить должности." }
    { key: "#recruiter_no_jobs", text: "Им нет работы, мне нет работников. Что-то здесь не так." }
    { key: "#recruiter_no_some_workers", text: "Мне всё ещё нужно несколько работников на открытые места." }
    { key: "#recruiter_need_more_workers", text: "Нужно гораздо больше работников. Список только растёт." }

    { key: "#barge_have_no_place_for_dock", text: "Интересно, есть ли в этом городе какие-нибудь достопримечательности, которые я мог бы увидеть, пока они разгружают мой корабль." }
    { key: "#barge_docked_wait_for_dockpushers", text: "Мы ждём, когда груз доставят на наш корабль." }
    { key: "#barge_city_not_trades", text: "Не знаю, зачем мы приехали. Этот город никогда не торгует, а береговой отпуск скучный." }
    { key: "#barge_i_like_to_trage", text: "Я люблю искусство сделки! Не могу дождаться, чтобы обменять свои припасы." }
    { key: "#barge_amazing_trades", text: "Какое обильное путешествие!" }

    { key: "#dancer_i_like_festivals", text: "Многие люди заболели в городе. Надеюсь, я ничего не подхвачу!" }
    { key: "#dancer_desease_can_start_at_any_moment", text: "Я не могу хорошо прыгать и танцевать без достаточного количества еды!" }
    { key: "#dancer_no_food_in_city", text: "Захватчикам было бы нетрудно захватить наш город. Ничто его не защищает." }
    { key: "#dancer_city_not_safety_workers_leaving", text: "Ещё один танцевальный партнёр потерян из-за нехватки работников! Я ненавижу танцевать одна." }
    { key: "#dancer_need_workers", text: "Мы должны сделать больше, чтобы умилостивить богов - и быстро!" }
    { key: "#dancer_gods_are_angry", text: "Репутация этого города хуже, чем у жонглёра! Надеюсь, мы не будем атакованы." }
    { key: "#dancer_city_is_bad", text: "Если бы я не была так легка на ногах, я бы спотыкалась обо всех этих безработных людей!" }
    { key: "#dancer_much_unemployments", text: "(Зевок) Мне нужно развлечься!" }
    { key: "#dancer_salary_too_low", text: "Этот город примерно так же хорош, как любой другой город, полагаю." }
    { key: "#dancer_city_is_good", text: "Этот город фантастический!" }
    { key: "#dancer_city_is_amazing", text: "Эти фестивальные толпы такие восторженные, что заставляют меня прыгать выше." }

    { key: "#homeless_i_was_kicked_out_of_my_home", text: "Меня выгнали из моего дома, и это не моя вина." }
    { key: "#homeless_i_cant_find_a_place_to_live", text: "Я не могу найти место для жизни!" }
    { key: "#homeless_no_job_in_city", text: "Нет работы и нет крыши. Этому городу я не нужен." }
    { key: "#homeless_no_food_in_city", text: "Я голоден и бездомный. Здесь оставаться нельзя." }
    { key: "#homeless_tax_too_high", text: "Налоги отняли мой дом. Теперь хотят и остатки достоинства." }
    { key: "#homeless_salary_too_low", text: "Здешняя плата не купит даже угол, где переночевать." }
    { key: "#homeless_found_new_house", text: "Дом со свободным местом! Может, удача повернулась." }
    { key: "#homeless_no_house_for_me", text: "В этом городе для меня больше нет места. Ухожу." }
    { key: "#homeless_need_workers", text: "Работники нужны, а я сплю на улице. Объясните логику." }
    { key: "#homeless_city_is_bad", text: "Милость фараона — пепел. Неудивительно, что я лишился дома." }
    { key: "#homeless_gods_are_angry", text: "Боги сердятся. Сначала страдают храмы — потом такие, как я." }
    { key: "#homeless_city_bad_reputation", text: "Репутация города пуста, как мой спальный мешок." }
    { key: "#homeless_city_is_good", text: "Город для других хорош. Мне бы только дверь, которая откроется." }

    { key: "#buyer_goto_store", text: "Иду на зернохранилище и склад. Пожелайте мне крепких ног!" }
    { key: "#buyer_back_to_market", text: "Обратно на базар с полной поклажей. Не отставайте, мальчики!" }
    { key: "#buyer_city_has_low_health", text: "Люди болеют — и всё равно ждут свежую еду на столе." }
    { key: "#buyer_no_food_in_city", text: "Пустые амбары! Чем мне наполнять эти корзины?" }
    { key: "#buyer_city_have_no_army", text: "Нет фортов? Налётчики могут утащить каждую корзину по дороге." }
    { key: "#buyer_much_unemployments", text: "Столько праздных рук, а помочь тащить товар некому." }
    { key: "#buyer_gods_are_angry", text: "Боги выглядят сердитыми. Даже базар не поторгуется с ними." }
    { key: "#buyer_city_is_bad_reputation", text: "Репутация города так низка, что торговцы не рискнут везти сюда телеги." }
    { key: "#buyer_too_much_unemployments", text: "Безработица высока. Голодные люди — плохие покупатели." }
    { key: "#buyer_low_entertainment", text: "Давно не было праздника. Немного музыки сократило бы эти походы." }
    { key: "#buyer_city_is_good", text: "Город неплох — короткие дороги и полные полки." }
    { key: "#buyer_city_is_amazing", text: "Лучший город для закупщицы! Всё нужное — за углом." }

    { key: "#marketboy_these_baskets_are_too_heavy", text: "Эти корзины слишком тяжёлые для такого маленького ребёнка, как я!" }
    { key: "#marketboy_bossy_lady_makes_me_carry_goods", text: "Эта властная дама заставляет меня таскать товары весь день!" }
    { key: "#marketboy_one_day_ill_run_the_bazaar", text: "Сейчас я только ношу корзины, но однажды буду управлять базаром." }
    { key: "#marketboy_runaway", text: "Она меня бросила! Ладно — сам понесу эти корзины домой." }
    { key: "#marketboy_disease_risk", text: "Все кашляют. Можно поставить корзины и помыть руки?" }
    { key: "#marketboy_no_food_in_city", text: "Амбары пусты? Тогда зачем я таскаю еду по всему городу?" }
    { key: "#marketboy_city_have_no_army", text: "Нет фортов? Если набегут — сначала схватят мои корзины!" }
    { key: "#marketboy_need_workers", text: "Базару нужны руки. А мои уже заняты!" }
    { key: "#marketboy_gods_are_angry", text: "Боги злятся. Может, им тоже не нравится мятый фрукт." }
    { key: "#marketboy_city_is_bad", text: "Город злой. Даже собаки лают на мои корзины." }
    { key: "#marketboy_much_unemployment", text: "Столько бездельников — и никто не поможет понести!" }
    { key: "#marketboy_low_entertainment", text: "Праздников давно не было. Хоть бы парад сократил дорогу." }
    { key: "#marketboy_city_is_good", text: "Город ничего. Короткие дороги и покупательница знает путь." }
    { key: "#marketboy_city_is_amazing", text: "Лучший город для корзин! Когда-нибудь у меня будет своя лавка." }

    { key: "#engineer_extreme_damage_level", text: "Многие люди в гораздо худшем состоянии, чем здания. Надеюсь, всё не станет хуже." }
    { key: "#engineer_i_am_works", text: "Эти стены не рухнут на моей смене." }
    { key: "#engineer_starvation_might_not_affect_strength", text: "Голодание может не влиять на прочность этих зданий, но оно точно влияет на мою!" }
    { key: "#engineer_no_food_in_city", text: "Голодание может не влиять на прочность этих зданий, но оно точно влияет на мою!" }
    { key: "#engineer_how_to_defend_ourselves", text: "Как мы должны защищаться? Оборона города смехотворна." }
    { key: "#engineer_city_not_safety", text: "Как мы должны защищаться? Оборона города смехотворна." }
    { key: "#engineer_why_does_it_matter_if_buildings_collapse", text: "Какая разница, если эти здания рухнут? В них всё равно нет работников." }
    { key: "#engineer_high_damage_level", text: "Какая разница, если эти здания рухнут? В них всё равно нет работников." }
    { key: "#engineer_if_gods_are_angry", text: "Если боги сердиты, даже лучший архитектор не сможет исправить ущерб, который они причиняют." }
    { key: "#engineer_gods_are_angry", text: "Если боги сердиты, даже лучший архитектор не сможет исправить ущерб, который они причиняют." }
    { key: "#engineer_our_city_reputation_is_low", text: "Репутация нашего города настолько низка, что боюсь, наши враги нападут." }
    { key: "#engineer_city_has_bad_reputation", text: "Репутация нашего города настолько низка, что боюсь, наши враги нападут." }
    { key: "#engineer_by_estimation_a_lot_of_people_are_out_of_work", text: "По моим оценкам, много людей без работы." }
    { key: "#engineer_need_more_workers", text: "По моим оценкам, много людей без работы." }
    { key: "#engineer_ho_hum_even_architects_like_fun", text: "Хо хум. Даже архитекторам нравится немного веселья время от времени." }
    { key: "#engineer_low_entertainment", text: "Хо хум. Даже архитекторам нравится немного веселья время от времени." }
    { key: "#engineer_life_here_could_be_worse", text: "Жизнь здесь могла быть намного хуже." }
    { key: "#engineer_city_is_bad", text: "Жизнь здесь могла быть намного хуже." }
    { key: "#engineer_this_city_has_everything", text: "В этом городе есть всё, чего может желать сердце архитектора!" }
    { key: "#engineer_city_is_good", text: "В этом городе есть всё, чего может желать сердце архитектора!" }
    { key: "#engineer_there_are_so_many_places_in_poor_condition", text: "Здесь так много мест в плохом состоянии, что я едва успеваю." }
    { key: "#engineer_i_hope_i_m_credited_for_great_condition", text: "Надеюсь, меня отметят за отличное состояние этого города." }
    { key: "#engineer_city_is_amazing", text: "Надеюсь, меня отметят за отличное состояние этого города." }

    { key: "#brick_bricklaying_time_at_monument", text: "Пора класть кирпичи на монументе!" }
    { key: "#brick_monument_will_be_strong", text: "Этот монумент будет крепким!" }
    { key: "#brick_waiting_for_bricks", text: "Всё ещё жду кирпичи. Крестьяне, пошевеливайтесь!" }
    { key: "#brick_looking_for_spot", text: "Ищу следующий участок стены, который поднять." }
    { key: "#brick_work_statue", text: "Чуть раствора — и статуя снова будет выглядеть гордо." }
    { key: "#brick_return_to_guild", text: "Обратно в гильдию. Рукам не помешает отдых." }
    { key: "#brick_leaving_site", text: "Тут больше делать нечего — ухожу со стройки." }
    { key: "#brick_disease_risk", text: "Тут пахнет болезнью. Трудно класть кирпичи, когда трясутся руки." }
    { key: "#brick_no_food_in_city", text: "Амбары пусты? Голодный каменщик кривые стены кладёт." }
    { key: "#brick_city_have_no_army", text: "Нет фортов? Один набег — и монумент станет руинами ещё до конца стройки." }
    { key: "#brick_gods_are_angry", text: "Боги злятся. Даже сырцовые кирпичи трескаются под их взглядом." }
    { key: "#brick_low_entertainment", text: "Праздников давно не было. Даже каменщикам нужен день без лесов." }
    { key: "#brick_city_is_good", text: "Этот город крепкий! Хороший фундамент для великих монументов." }
    { key: "#brick_city_is_amazing", text: "Лучший город, для которого я строил. Эти стены будут стоять вечно!" }

    { key: "#carpenter_work_my_tools_need_for_monument", text: "Мои инструменты нужны на монументе!" }
    { key: "#carpenter_this_monument_will_be_short", text: "Этот монумент ненадолго задержит — древесина готова." }
    { key: "#carpenter_work_wall", text: "Сначала леса. Потом настоящая работа наверху." }
    { key: "#carpenter_looking_for_spot", text: "Ищу следующую балку, которую поставить." }
    { key: "#carpenter_return_to_guild", text: "Обратно в гильдию. Опять опилки в волосах." }
    { key: "#carpenter_work_garden", text: "Чуть столярки — и этот сад будет как надо." }
    { key: "#carpenter_disease_risk", text: "Тут пахнет болезнью. Трудно держать долото, когда трясутся руки." }
    { key: "#carpenter_no_food_in_city", text: "Амбары пусты? Голодный столяр кривой брус пилит." }
    { key: "#carpenter_city_have_no_army", text: "Нет фортов? Один набег — и эти леса станут дровами." }
    { key: "#carpenter_gods_are_angry", text: "Боги злятся. Даже хороший кедр коробится под их взглядом." }
    { key: "#carpenter_low_entertainment", text: "Праздников давно не было. Даже столярам нужен день без лесов." }
    { key: "#carpenter_city_is_good", text: "Этот город крепкий! Хорошая столярка любит хороший фундамент." }
    { key: "#carpenter_city_is_amazing", text: "Лучший город, для которого я строил. Эти балки будут держать вечно!" }

    { key: "#fireman_desease_can_start_at_any_moment", text: "Надеюсь, чума не вспыхнет. Чума может распространяться как лесной пожар." }
    { key: "#fireman_no_food_in_city", text: "Даже когда пожары горят, всё, о чём я могу думать, это насколько я голоден." }
    { key: "#fireman_city_not_safety_workers_leaving", text: "Если наши враги вторгнутся, весь город может сгореть дотла." }
    { key: "#fireman_need_workers", text: "Боюсь, что некоторые из этих полупустых зданий могут загореться. Хотел бы я, чтобы было больше работников." }
    { key: "#fireman_hight_fire_level", text: "Огненный гнев богов обрушится на нас, если мы не проявим больше уважения." }
    { key: "#fireman_gods_are_angry", text: "Я и не мечтал бы позволить своей репутации упасть так низко. Плохая репутация нашего города приглашает к нападению." }
    { key: "#fireman_need_more_workers", text: "У меня было больше людей-добровольцев в пожарную службу. Этим людям нужна работа." }
    { key: "#fireman_low_entertainment", text: "Пожаротушение - тяжёлая работа, и я бы с удовольствием остыл с хорошим шоу. Здесь этого недостаточно." }
    { key: "#fireman_gods_are_pleasures", text: "Я доволен этим городом." }
    { key: "#fireman_city_is_amazing", text: "Этот город классный." }
    { key: "#fireman_fighting_fire", text: "Я не могу говорить сейчас. Я занят тушением этого пожара." }
    { key: "#fireman_going_to_fire", text: "Этот пожар может сжечь весь город дотла, если я не буду действовать быстро!" }
    { key: "#fireman_fighting_fire_also", text: "Ух, это горячо!" }

    { key: "#cartpusher_have_no_place_for_goods", text: "Я не повезу эти припасы дальше, пока кто-нибудь не будет доступен, чтобы их разгрузить."}
    { key: "#cartpusher_i_have_time_for_rest", text: "Никто не может принять эти товары! Это нормально, я могу использовать отдых."}
    { key: "#cartpusher_road_too_long", text: "Мне придётся идти через весь город с этими товарами. Это займёт весь день!"}
    { key: "#cartpusher_i_have_no_destination", text: "Мы делаем больше, чем наша доля работы. Нам нужно больше помощи."}
    { key: "#cartpusher_back_to_home", text: "Я подожду здесь, пока освободится место для этого."}
    { key: "#cartpusher_delivering_items", text: "Я уже там? Я не могу тащить эти товары намного дальше."}
    { key: "#cartpusher_disease_risk", text: "Тут пахнет болезнью. Трудно толкать тележку в лихорадке." }
    { key: "#cartpusher_no_food_in_city", text: "Амбары пусты? Тогда ради чего я всё это таскаю?" }
    { key: "#cartpusher_city_have_no_army", text: "Нет фортов? Один набег — и моя тележка станет добычей." }
    { key: "#cartpusher_gods_are_angry", text: "Боги злятся. Даже колёса скрипят, будто дурное знамение." }
    { key: "#cartpusher_low_entertainment", text: "Праздников давно не было. Спине носильщика тоже нужен выходной." }
    { key: "#cartpusher_city_is_good", text: "Этот город крепкий! Короткие дороги и полные склады." }
    { key: "#cartpusher_city_is_amazing", text: "Лучший город, для которого я таскал грузы. Эти клади сами катятся!" }

    { key: "#docker_need_more_help", text: "Мы делаем больше, чем наша доля работы. Нам нужно больше помощи." }
    { key: "#docker_wait_until_space_opens_up", text: "Я подожду здесь, пока освободится место для этого." }
    { key: "#docker_cant_haul_goods_much_farther", text: "Я уже там? Я не могу тащить эти товары намного дальше." }
    { key: "#docker_disease_risk", text: "На пристани пахнет болезнью. Трудно таскать груз, когда воздух тяжёлый." }
    { key: "#docker_no_food_in_city", text: "Амбары пусты? Корабли приходят голодными — и мы тоже." }
    { key: "#docker_city_have_no_army", text: "Нет фортов? Один набег — и эта гавань станет добычей." }
    { key: "#docker_gods_are_angry", text: "Боги злятся. Даже река, кажется, тянет не туда." }
    { key: "#docker_low_entertainment", text: "Праздников давно не было. Докерам тоже нужен сход на берег." }
    { key: "#docker_city_is_good", text: "В этой гавани всё споро! Короткие рейсы и полные склады." }
    { key: "#docker_city_is_amazing", text: "Лучший порт, где я работал. Эти ящики сами выходят на берег!" }

    { key: "#enemy_chariot_attacking", text: "Вперёд! Раздавите их колёсами!" }
    { key: "#enemy_chariot_marching", text: "Пыль от наших колёс задушит этот город." }
    { key: "#enemy_chariot_waiting", text: "Держать строй. Скоро атака." }
    { key: "#enemy_chariot_leaving", text: "Отходим! Живыми уйдём — ещё повоюем." }
    { key: "#enemy_chariot_city_will_fall", text: "Ваши стены не остановят колесницы." }
    { key: "#enemy_chariot_no_match", text: "Пехота нам не ровня!" }
    { key: "#enemy_chariot_for_glory", text: "За славу и добычу!" }

    { key: "#enemy_archer_shooting", text: "Пли! Засыпьте небо стрелами!" }
    { key: "#enemy_archer_marching", text: "Вперёд. Стены не спасут от наших стрел." }
    { key: "#enemy_archer_waiting", text: "Стоять. По сигналу — натягивайте." }
    { key: "#enemy_archer_leaving", text: "Отходим! Ещё прольём кровь стрелами." }
    { key: "#enemy_archer_city_will_fall", text: "Этот город падёт под нашими стрелами." }
    { key: "#enemy_archer_arrows_ready", text: "Луки наготове! Никто не уйдёт." }
    { key: "#enemy_archer_for_glory", text: "За славу и добычу!" }

    { key: "#enemy_sword_attacking", text: "Сталь и кровь! Рубите их!" }
    { key: "#enemy_sword_marching", text: "Вперёд. К ночи этот город сгорит." }
    { key: "#enemy_sword_waiting", text: "Стоять. По сигналу — удар." }
    { key: "#enemy_sword_leaving", text: "Отходим! Вернёмся с новыми клинками." }
    { key: "#enemy_sword_no_army", text: "Нет фортов? Город уже наш." }
    { key: "#enemy_sword_no_food", text: "Они голодают. Мягкая добыча." }
    { key: "#enemy_sword_disease", text: "Улицы воняют болезнью. Тем проще." }
    { key: "#enemy_sword_need_workers", text: "Даже мастерские пустуют. Жалко смотреть." }
    { key: "#enemy_sword_gods_angry", text: "Боги отвернулись от них. Мы — тоже, но после золота." }
    { key: "#enemy_sword_city_is_bad", text: "Милость фараона — пепел. Никто не будет оплакивать это место." }
    { key: "#enemy_sword_low_entertainment", text: "Нет праздников — нет духа. Сломаются с первого натиска." }
    { key: "#enemy_sword_city_is_good", text: "Аккуратный город. Жаль, что мы здесь, чтобы его разнести." }
    { key: "#enemy_sword_city_is_amazing", text: "Такое богатство. Добыча будет великолепной." }
    { key: "#enemy_sword_for_glory", text: "За славу и меч!" }

    { key: "#enemy_spearman_shooting", text: "Бросай! Пусть копья найдут цель!" }
    { key: "#enemy_spearman_marching", text: "Вперёд. Наши копья проредят их строй." }
    { key: "#enemy_spearman_waiting", text: "Стоять. Готовьте следующий бросок." }
    { key: "#enemy_spearman_leaving", text: "Отходим! Копья пригодятся в другой день." }
    { key: "#enemy_spearman_city_will_fall", text: "Этот город падёт под нашими копьями." }
    { key: "#enemy_spearman_spears_ready", text: "Копья наготове! Никто не устоит." }
    { key: "#enemy_spearman_for_glory", text: "За славу и копьё!" }

    { key: "#enemy_archer_shooting", text: "Огонь! Затмите небо стрелами!" }
    { key: "#enemy_archer_marching", text: "Луки наготове. Их улицы обагрятся." }
    { key: "#enemy_archer_waiting", text: "Стоять. Ждём дистанции." }
    { key: "#enemy_archer_leaving", text: "Отходим! Стрелы пригодятся в другой день." }
    { key: "#enemy_archer_city_will_fall", text: "Ваши стены не спасут от града стрел." }
    { key: "#enemy_archer_arrows_ready", text: "Тетива натянута. Кто умрёт первым?" }
    { key: "#enemy_archer_for_glory", text: "За славу — и меткий выстрел!" }

    { key: "#enemy_transport_created", text: "Отчаливаем! Их берег наш." }
    { key: "#enemy_transport_sailing", text: "Держи вёсла. Скоро высадка." }
    { key: "#enemy_transport_disembarking", text: "На берег! Опустошите трюм стали!" }
    { key: "#enemy_transport_idle", text: "Корпус ждёт. Войска готовы к высадке." }
    { key: "#enemy_transport_no_army", text: "Нет их военных кораблей? Эти воды наши." }
    { key: "#enemy_transport_no_food", text: "Город голодает. Высадка будет лёгкой." }
    { key: "#enemy_transport_disease", text: "Болезнь на их пристанях. Мягкая добыча." }
    { key: "#enemy_transport_need_workers", text: "Даже верфи пустуют. Жалкий порт." }
    { key: "#enemy_transport_gods_angry", text: "Боги отвернулись от них. Прилив с нами." }
    { key: "#enemy_transport_city_is_bad", text: "Милость фараона — пепел. Флот их не спасёт." }
    { key: "#enemy_transport_low_entertainment", text: "Нет праздников — нет духа. Сломаются на берегу." }
    { key: "#enemy_transport_city_is_good", text: "Хороший порт. Жаль, что мы здесь, чтобы его взять." }
    { key: "#enemy_transport_city_is_amazing", text: "Богатые причалы. Добыча заполнит трюмы." }
    { key: "#enemy_transport_for_glory", text: "За славу — и плацдарм!" }

    { key: "#enemy_warship_created", text: "Поднять паруса! Их гавань наша." }
    { key: "#enemy_warship_idle", text: "Держать позицию. Следите за их флотом." }
    { key: "#enemy_warship_pursuing", text: "Гоните их! Ни один корабль не уйдёт." }
    { key: "#enemy_warship_attacking", text: "Огонь! Тараньте и топите!" }
    { key: "#enemy_warship_no_army", text: "Нет фортов на берегу? Причалы беззащитны." }
    { key: "#enemy_warship_no_food", text: "Они голодают. Мягкая добыча ждёт." }
    { key: "#enemy_warship_disease", text: "Чума в их городе. Лёгкая добыча." }
    { key: "#enemy_warship_need_workers", text: "Нехватка рабочих. Стены рухнут." }
    { key: "#enemy_warship_gods_angry", text: "Даже боги отвернулись от них." }
    { key: "#enemy_warship_city_is_bad", text: "Слабый город. Идеален для набега." }
    { key: "#enemy_warship_low_entertainment", text: "Нет праздников. Дух уже сломлен." }
    { key: "#enemy_warship_city_is_good", text: "Богатые причалы. Впереди богатый груз." }
    { key: "#enemy_warship_city_is_amazing", text: "Такое богатство. Добыча будет великолепной." }
    { key: "#enemy_warship_for_glory", text: "За славу и море!" }

    { key: "#ferry_landing_ok", text: "Причал связан с другим берегом и укомплектован. Горожане могут переправляться." }
    { key: "#ferry_boat_ready", text: "У пристани готов. Кто переправляется?" }
    { key: "#ferry_boat_going", text: "Отчаливаем! Следующий берег впереди." }
    { key: "#ferry_boat_at_destination", text: "Прибыли. Осторожно на причал." }
    { key: "#ferry_boat_returning", text: "Возвращаемся. Не мешайте течению." }
    { key: "#ferry_boat_waiting", text: "Ждём паром на другой стороне." }
    { key: "#ferry_boat_disease_risk", text: "На переправе пахнет хворью. Трудно грести в таком воздухе." }
    { key: "#ferry_boat_no_food_in_city", text: "Пустые амбары? Голодные пассажиры всё равно хотят на тот берег." }
    { key: "#ferry_boat_city_have_no_army", text: "Нет фортов? Один набег — и этот паром станет добычей." }
    { key: "#ferry_boat_gods_are_angry", text: "Боги злятся. Даже течение тянет не туда." }
    { key: "#ferry_boat_low_entertainment", text: "Праздников давно не было. Паромщикам тоже нужен сход на берег." }
    { key: "#ferry_boat_city_is_good", text: "Эта переправа споро! Короткие рейсы и полные пристани." }
    { key: "#ferry_boat_city_is_amazing", text: "Лучший паром, где я работал. Эти причалы сами вас встречают!" }

    { key: "#pharaoh_inspecting_city", text: "Я иду среди своего народа. Пусть увидят своего фараона." }
    { key: "#pharaoh_disease_risk", text: "Лихорадка на моих улицах? Врачи всё исправят." }
    { key: "#pharaoh_no_food_in_city", text: "Пустые амбары при моём правлении? Этого не будет." }
    { key: "#pharaoh_city_have_no_army", text: "Нет фортов? Один набег — и город падёт. Поднимите знамёна." }
    { key: "#pharaoh_gods_are_angry", text: "Боги хмурятся. Даже фараон должен слышать храмы." }
    { key: "#pharaoh_low_entertainment", text: "Праздников давно не было. Мой народ достоин музыки и вина." }
    { key: "#pharaoh_city_is_good", text: "Славный город. Порядок, хлеб и верность — как и должно быть." }
    { key: "#pharaoh_city_is_amazing", text: "Этот город сияет, как Нил на рассвете. Египет гордится!" }

    { key: "#plagued_i_feel_awful", text: "Мне так плохо... всё кружится и горит." }
    { key: "#plagued_fever_spreads", text: "Лихорадка расползается. Отойдите — я не могу остановиться." }
    { key: "#plagued_no_food_in_city", text: "Пустые амбары и горячий жар. Вот так голодать." }
    { key: "#plagued_city_have_no_army", text: "Нет фортов? Болезнь возьмёт город раньше любого врага." }
    { key: "#plagued_gods_are_angry", text: "Боги злятся. Это их проклятие ползёт во мне?" }
    { key: "#plagued_low_entertainment", text: "Праздников давно не было... только кашель на улицах." }
    { key: "#plagued_city_is_good", text: "Город казался нормальным. Почему эта лихорадка выбрала меня?" }
    { key: "#plagued_city_is_amazing", text: "Говорят, лучший город — так почему я умираю на его улицах?" }

    { key: "#protestor_we_want_justice", text: "Мы хотим справедливости! Услышьте наши голоса на улице!" }
    { key: "#protestor_tax_too_high", text: "Эти налоги выжимают нас досуха! Хватит!" }
    { key: "#protestor_wages_too_low", text: "На нашу плату хлеба не купить. Справедливая оплата — или мы остаёмся!" }
    { key: "#protestor_no_jobs", text: "Нет работы, нет надежды — и вы ждёте тишины?" }
    { key: "#protestor_no_food_in_city", text: "Пустые амбары! Как долго нам голодать молча?" }
    { key: "#protestor_city_have_no_army", text: "Нет фортов? Нас оставляют беззащитными и обложенными налогами!" }
    { key: "#protestor_gods_are_angry", text: "Даже боги хмурятся. Этот город сбился с пути!" }
    { key: "#protestor_low_entertainment", text: "Ни праздников, только голод и налоги. Что это за жизнь?" }
    { key: "#protestor_city_is_good", text: "Говорят, город в порядке. Для кого?" }
    { key: "#protestor_city_is_amazing", text: "Удивительный город? Скажите это пустым желудкам и пустым кошелькам!" }

    { key: "#rioter_burn_it_down", text: "Сжечь всё! Этот город услышит огонь!" }
    { key: "#rioter_tax_too_high", text: "Сначала сборщики налогов — потом весь ваш красивый город!" }
    { key: "#rioter_wages_too_low", text: "Кормите нас объедками — мы разобьём то, что не можем купить!" }
    { key: "#rioter_no_jobs", text: "Нет работы? Тогда сделаем свою — с факелами!" }
    { key: "#rioter_no_food_in_city", text: "Пустые амбары! Возьмём нужное из ваших складов!" }
    { key: "#rioter_city_have_no_army", text: "Нет фортов? Между нами и дворцом ничего нет!" }
    { key: "#rioter_gods_are_angry", text: "Боги в ярости — и мы тоже! Снести всё!" }
    { key: "#rioter_low_entertainment", text: "Нет праздников? Вот вам зрелище — смотрите, как падают здания!" }
    { key: "#rioter_city_is_good", text: "Хороший город? Хорош для богатых. Не для нас!" }
    { key: "#rioter_city_is_amazing", text: "Удивительные улицы — гореть будут ярко этой ночью!" }

    { key: "#robber_maybe_stealing_will_get_attention", text: "Может, воровство привлечёт ко мне внимание!" }
    { key: "#robber_i_take_what_i_want", text: "Беру, что хочу!" }
    { key: "#robber_more_profitable_than_other_jobs", text: "Прибыльнее любой другой работы в этом городе." }
    { key: "#robber_take_take_take", text: "Бери, бери, бери!" }
    { key: "#robber_tax_too_high", text: "Налоги берут у вас — я беру у дворца!" }
    { key: "#robber_wages_too_low", text: "Зарплата мизерная? Мои руки находят лучше." }
    { key: "#robber_no_jobs", text: "Нет честной работы? Ладно. Нечестная кормит." }
    { key: "#robber_no_food_in_city", text: "Пустые амбары? Золото всё равно наполняет карманы." }
    { key: "#robber_city_have_no_army", text: "Нет фортов? Лёгкие улицы для тихого вора." }
    { key: "#robber_gods_are_angry", text: "Боги злятся? Хорошая ширма — вините небо, не меня." }
    { key: "#robber_low_entertainment", text: "Нет праздников? Воровство — моё развлечение." }
    { key: "#robber_city_is_good", text: "Хороший город. Хорошие кошельки облегчить." }
    { key: "#robber_city_is_amazing", text: "Лучший город для грабежа — тугие кошельки повсюду!" }

    { key: "#slave_break_our_chains", text: "Разорвите цепи! Больше никаких хозяев!" }
    { key: "#slave_tax_too_high", text: "Вас облагают налогом — нас бичом. Восстаньте!" }
    { key: "#slave_wages_too_low", text: "Свободные голодают на объедках. Рабы берут своё!" }
    { key: "#slave_no_jobs", text: "Нет работы для свободных? Тогда свободные в восстание!" }
    { key: "#slave_no_food_in_city", text: "Пустые амбары, а мы голодаем в цепях. Хватит!" }
    { key: "#slave_city_have_no_army", text: "Нет фортов? Ничто не остановит нас у дворца!" }
    { key: "#slave_gods_are_angry", text: "Даже боги ненавидят этот город. Бейте с нами!" }
    { key: "#slave_low_entertainment", text: "Рабам не праздники — только факел!" }
    { key: "#slave_city_is_good", text: "Хороший город для свободных. Теперь берём своё!" }
    { key: "#slave_city_is_amazing", text: "Удивительные улицы — освободить или сжечь!" }

    { key: "#soldier_no_enemies_sighted", text: "Врагов не видно. Дозор спокоен." }
    { key: "#soldier_ready_approaching_enemy", text: "Готовьтесь! Враг приближается — держите строй!" }
    { key: "#soldier_no_trouble_defeating_army", text: "Мы без труда разобьём это войско." }
    { key: "#soldier_enemy_is_fierce", text: "Этот враг свиреп. Стойко за фараона!" }
    { key: "#soldier_disease_risk", text: "Лихорадка в рядах. Трудно маршировать дрожащими руками." }
    { key: "#soldier_no_food_in_city", text: "Пустые амбары? Голодный солдат плохо дерётся." }
    { key: "#soldier_gods_are_angry", text: "Боги злятся. Дурная примета перед боем." }
    { key: "#soldier_low_entertainment", text: "Праздников давно не было. Даже солдатам нужен день без дозора." }
    { key: "#soldier_city_is_good", text: "Крепкий город. Стоит защищать." }
    { key: "#soldier_city_is_amazing", text: "Лучший город, который я охранял. За фараона!" }

    { key: "#tower_sentry_no_enemies_sighted", text: "Врагов не видно. Стена спокойна." }
    { key: "#tower_sentry_ready_approaching_enemy", text: "Готовьтесь! Враг приближается — стреляйте!" }
    { key: "#tower_sentry_no_trouble_defeating_army", text: "С башни мы без труда разобьём это войско." }
    { key: "#tower_sentry_enemy_is_fierce", text: "Этот враг свиреп. Держите стену за фараона!" }
    { key: "#tower_sentry_disease_risk", text: "Лихорадка на стенах. Трудно нести дозор дрожащими руками." }
    { key: "#tower_sentry_no_food_in_city", text: "Пустые амбары? Голодный часовой плохо смотрит." }
    { key: "#tower_sentry_gods_are_angry", text: "Боги злятся. Дурная примета для дозора." }
    { key: "#tower_sentry_low_entertainment", text: "Праздников давно не было. Даже часовым нужен день без стены." }
    { key: "#tower_sentry_city_is_good", text: "Крепкий город. Стоит стеречь с этой башни." }
    { key: "#tower_sentry_city_is_amazing", text: "Лучший город, который я стерег. За фараона!" }

    { key: "#stonemason_ready", text: "Камень готов. Пора поднимать памятник!" }
    { key: "#stonemason_going_to_work", text: "На площадку — блоки сами себя не уложат." }
    { key: "#stonemason_working_ground", text: "Кладу камень на твёрдую землю. Ровнее." }
    { key: "#stonemason_working_wall", text: "Ещё ряд камня на стену!" }
    { key: "#stonemason_work_complete", text: "Пока всё. Обратно в гильдию." }
    { key: "#stonemason_looking_for_work", text: "Ищу следующее место для камня." }
    { key: "#stonemason_disease_risk", text: "Лихорадка на площадке. Трудно поднимать камень дрожащими руками." }
    { key: "#stonemason_no_food_in_city", text: "Пустые амбары? Голодный каменщик кладёт кривые ряды." }
    { key: "#stonemason_city_have_no_army", text: "Нет фортов? Один набег — и памятник рухнет." }
    { key: "#stonemason_gods_are_angry", text: "Боги злятся. Даже хороший камень трескается под их взглядом." }
    { key: "#stonemason_low_entertainment", text: "Праздников давно не было. Даже каменщикам нужен день без лесов." }
    { key: "#stonemason_city_is_good", text: "Крепкий город! Хороший фундамент для великих памятников." }
    { key: "#stonemason_city_is_amazing", text: "Лучший город, для которого я строил. Эти камни стоят вечно!" }

    { key: "#reed_to_the_marsh_i_march", text: "К болоту марш!" }
    { key: "#reed_will_make_some_fine_papyrus", text: "Из этих тростников выйдет отличный папирус." }
    { key: "#reed_disease_risk", text: "Лихорадка в болотах. Трудно резать тростник дрожащими руками." }
    { key: "#reed_no_food_in_city", text: "Пустые амбары? Голодный сборщик режет корявые связки." }
    { key: "#reed_city_have_no_army", text: "Нет фортов? Один набег — и эти болота достанутся захватчикам." }
    { key: "#reed_gods_are_angry", text: "Боги злятся. Даже хороший тростник вянет под их взглядом." }
    { key: "#reed_low_entertainment", text: "Праздников давно не было. Даже болотным рабочим нужен день без грязи." }
    { key: "#reed_city_is_good", text: "Крепкий город! Хороший тростник для тонкого папируса." }
    { key: "#reed_city_is_amazing", text: "Лучший город, для которого я собирал. Эти тростники станут свитками навеки!" }


    { key: "#governor_city_left_much_nobles", text: "Слишком много знати покидает этот город!" }
    { key: "#noble_taking_a_stroll", text: "Неспешная прогулка. Простолюдинам стоит посторониться." }
    { key: "#noble_returning_home", text: "Домой в усадьбу. Эти пыльные улицы утомляют человека положения." }
    { key: "#noble_disease_risk", text: "Лихорадка на улицах? Держите чернь подальше от моего двора." }
    { key: "#noble_no_food_in_city", text: "Пустые амбары? Знать не должна обедать отговорками." }
    { key: "#noble_city_have_no_army", text: "Нет фортов? Один набег — и моё имение в пепле. Недопустимо." }
    { key: "#noble_gods_are_angry", text: "Боги хмурятся. Даже лён и золото не подкупят небо." }
    { key: "#noble_low_entertainment", text: "Фестивалей давно не было. Знати нужны музыка, вино и зрелища." }
    { key: "#noble_city_is_good", text: "Город приличный. Соседи почти выглядят достойно." }
    { key: "#noble_city_is_amazing", text: "Лучший город для усадьбы! Сам фараон позавидовал бы этим улицам." }
    { key: "#governor_festival_was_near", text: "Ах, какой был праздник! Ещё тепло на улицах." }
    { key: "#governor_disease_risk", text: "На улицах хворь. Город правителя не должен пахнуть лихорадкой." }
    { key: "#governor_no_food_in_city", text: "Пустые амбары? Знать не останется без хлеба." }
    { key: "#governor_city_have_no_army", text: "Нет фортов? Один набег — и дворец станет добычей." }
    { key: "#governor_gods_are_angry", text: "Боги злятся. Даже при дворе шепчут о дурных знамениях." }
    { key: "#governor_low_entertainment", text: "Праздников давно не было. Даже правителям нужно развлечение." }
    { key: "#governor_city_is_good", text: "Крепкий город! Порядок на улицах и монеты в казне." }
    { key: "#governor_city_is_amazing", text: "Лучший город, которым я правил. Сам фараон был бы горд!" }

    { key: "#fishing_boat_ready", text: "Лодка у пристани. Экипаж ждёт прилива." }
    { key: "#fishing_boat_going_to_fish", text: "Идём к рыболовным угодьям." }
    { key: "#fishing_boat_fishing", text: "Тащим рыбу. Держите сети!" }
    { key: "#fishing_boat_going_to_wharf", text: "Возвращаемся к пристани с пустыми трюмами." }
    { key: "#fishing_boat_at_wharf", text: "У причала. Готовимся к новому рейсу." }
    { key: "#fishing_boat_returning_with_fish", text: "Идём назад с полным уловом!" }
    { key: "#fishing_boat_looking_for_spot", text: "Ищем место для лова. Воды непростые." }
    { key: "#fishing_boat_disease_risk", text: "Гавань воняет болезнью. Трудно ловить, когда экипаж слаб." }
    { key: "#fishing_boat_no_food_in_city", text: "Амбары пусты? Отлично — наш улов купят." }
    { key: "#fishing_boat_city_have_no_army", text: "Нет фортов? Налётчики заберут каждую лодку." }
    { key: "#fishing_boat_need_workers", text: "Пристаням нужны руки. Одна лодка город не прокормит." }
    { key: "#fishing_boat_gods_are_angry", text: "Боги злы. Даже рыба обходит наши сети." }
    { key: "#fishing_boat_city_is_bad", text: "Милость фараона — пепел. Флот это место не оплачет." }
    { key: "#fishing_boat_much_unemployment", text: "На берегу праздные, а экипажей на лодки всё равно мало." }
    { key: "#fishing_boat_low_entertainment", text: "Праздников давно не было. Рыбакам тоже нужен сход на берег." }
    { key: "#fishing_boat_city_is_good", text: "Хорошие воды и бойкая пристань. Неплохой причал." }
    { key: "#fishing_boat_city_is_amazing", text: "Лучшая рыбалка, что знал. Сети полны до полудня!" }

    { key: "#funeral_walker_ready", text: "Процессия готова. Идём за почтенным усопшим." }
    { key: "#funeral_walker_going_to_tomb", text: "К гробнице. Держите путь свободным и лампады ровными." }
    { key: "#funeral_walker_arrived", text: "Мы прибыли. Да примет гробница их с миром." }
    { key: "#funeral_walker_lost_path", text: "Дорога отказала. Придётся искать путь снова." }
    { key: "#funeral_walker_disease_risk", text: "По улицам ходит хворь. Даже на похоронах тесно." }
    { key: "#funeral_walker_no_food_in_city", text: "Амбары пусты, а мы всё хороним. Живые худеют." }
    { key: "#funeral_walker_city_have_no_army", text: "Нет фортов? Налётчики осквернят каждую гробницу." }
    { key: "#funeral_walker_need_workers", text: "Мало рук. Процессии ждут, пока памятники стоят недостроенными." }
    { key: "#funeral_walker_gods_are_angry", text: "Боги злы. Какое погребение их успокоит?" }
    { key: "#funeral_walker_city_is_bad", text: "Милость фараона — пепел. Даже гробницы кажутся брошенными." }
    { key: "#funeral_walker_much_unemployment", text: "На берегу праздные, а по похоронной дороге мало кто идёт." }
    { key: "#funeral_walker_low_entertainment", text: "Праздников давно не было. Траур заполняет каждую площадь." }
    { key: "#funeral_walker_city_is_good", text: "Хороший город для живых — и достойный покой для мёртвых." }
    { key: "#funeral_walker_city_is_amazing", text: "Какое великолепие! Даже гробницы сияют честью." }

    { key: "#malaria_problem", text: "(Не используется)" }
    { key: "#malaria_not_a_problem", text: "Малярия, похоже, здесь не проблема." }
    { key: "#malaria_outbreak_could_strike", text: "Вспышка малярии может произойти, если ничего не сделать." }

    { key: "#herbalist_no_food_in_city", text: "Пустые амбары? Трудно лечить, когда город голодает." }
    { key: "#herbalist_city_have_no_army", text: "Нет фортов? Один набег — и мои травы станут пеплом." }
    { key: "#herbalist_gods_are_angry", text: "Боги злятся. Даже хорошие снадобья не помогают под их взглядом." }
    { key: "#herbalist_low_entertainment", text: "Праздников давно не было. Даже травникам нужен день без обхода." }
    { key: "#herbalist_city_is_good", text: "В этом городе достаточно здорово! Короткие обходы и крепкие дома." }
    { key: "#herbalist_city_is_amazing", text: "Лучший город, где я лечил. Эти улицы почти сами исцеляются!" }

    { key: "#policeman_desease_can_start_at_any_moment", text: "С таким количеством слабых и больных людей я боюсь за будущее." }
    { key: "#policeman_no_food_in_city", text: "Я так долго не ел, что даже я подумываю о краже еды!" }
    { key: "#policeman_city_not_safety", text: "Если захватчики придут, похоже, мне придётся защищать город." }
    { key: "#policeman_need_workers", text: "Если бы я не наслаждался опасностью полицейской работы, я бы быстро взял одну из многих доступных работ." }
    { key: "#policeman_gods_are_angry", text: "Если бы я управлял делами, я бы уделял больше внимания богам." }
    { key: "#policeman_no_army", text: "Я слышал, наш город - лёгкая цель для захватчиков. У нас плохая репутация." }
    { key: "#policeman_much_unemployments", text: "Мне не нравится видеть столько безработных бездельников. Я не могу ходить по своему участку, не споткнувшись о них!" }
    { key: "#policeman_low_entertainment", text: "Этот город скучен. Я не могу найти хороших шоу для просмотра." }
    { key: "#policeman_city_is_good", text: "Этот город не идеален, но какой город идеален?" }
    { key: "#policeman_city_is_amazing", text: "Никогда не чувствовал себя спокойнее на обходе. Этот город потрясающий!" }
    { key: "#policeman_very_low_crime_level", text: "Если бы только базар торговал пончиками, этот город был бы идеальным." }
    { key: "#policeman_low_crime_level", text: "Здесь все дружелюбны. Никто не сообщает о преступлениях." }
    { key: "#policeman_usual_crime_level", text: "Несколько преступлений здесь, несколько преступлений там, но ничего необычного." }
    { key: "#policeman_need_more_workers", text: "Даже я не люблю ходить в этой части города!" }
    { key: "#policeman_iam_too_busy_that_talk", text: "Я действительно слишком занят, чтобы говорить сейчас - спросите меня позже." }
    { key: "#policeman_i_hope_my_work_is_need", text: "Я сделаю свою часть, чтобы убедиться, что этот город безопасен!" }
    { key: "#policeman_no_army_2", text: "Борьба с захватчиками не входила в мои должностные обязанности!" }
    { key: "#policeman_enemies_are_coming_2", text: "Эти негодяи не захватят город на моей смене!" }
    { key: "#policeman_enemies_are_coming", text: "Враг может вскоре победить, если я не получу помощи! " }

    { key: "#hunter_ostrich_investigate", text: "Следы на песке... страус был здесь недавно." }
    { key: "#hunter_ostrich_chase", text: "Вон он! Ноги быстрые, но мои стрелы быстрее." }
    { key: "#hunter_ostrich_hunting", text: "Страусы почти невидимы, когда прячут голову в песок. // охотник на страусов" }
    { key: "#hunter_ostrich_back", text: "Ну и ну, это БОЛЬШИЕ ножки!" }
    { key: "#hunter_ostrich_reroute_packed", text: "Груз тяжёлый, путь не тот. Найду другую дорогу назад." }
    { key: "#hunter_ostrich_look_packed", text: "Нужна свободная тропа к хижине с этой птицей на спине." }
    { key: "#hunter_ostrich_unloading", text: "Свежая дичь для хижины. Уже пахнет лучше ячменя." }
    { key: "#hunter_ostrich_disease_risk", text: "Тут пахнет болезнью. Не лучшая погода для охоты." }
    { key: "#hunter_ostrich_no_food_in_city", text: "Амбары пусты? Тогда мне лучше принести крупную птицу." }
    { key: "#hunter_ostrich_city_have_no_army", text: "Нет фортов? Один набег крокодилов — и город станет ужином." }
    { key: "#hunter_ostrich_need_workers", text: "Нужно больше рук. Я один все котлы не наполню." }
    { key: "#hunter_ostrich_gods_are_angry", text: "Боги злятся. Даже страусы это чувствуют." }
    { key: "#hunter_ostrich_city_is_bad", text: "Фараон нами недоволен. Добром это не кончится." }
    { key: "#hunter_ostrich_much_unemployment", text: "Слишком много бездельников. Хоть охота кого-то кормит." }
    { key: "#hunter_ostrich_low_entertainment", text: "Праздников давно не было. Пир со страусом всех бы взбодрил." }
    { key: "#hunter_ostrich_city_is_good", text: "Этот город классный." }
    { key: "#hunter_ostrich_city_is_amazing", text: "Лучший город, для которого я охотился. Так и держите!" }

    { key: "#hunter_antelope_investigate", text: "Следы копыт в пыли... здесь прошла антилопа." }
    { key: "#hunter_antelope_chase", text: "Вон она скачет! Быстра как ветер, но мой дротик быстрее." }
    { key: "#hunter_antelope_hunting", text: "Антилопы нам не соперники! Рога их не спасут." }
    { key: "#hunter_antelope_back", text: "Сегодня вечером будут стейки для всех." }
    { key: "#hunter_antelope_reroute_packed", text: "Туша тяжёлая, тропа не та. Найду другую дорогу к хижине." }
    { key: "#hunter_antelope_look_packed", text: "Нужна свободная тропа домой с этой антилопой на плечах." }
    { key: "#hunter_antelope_unloading", text: "Свежая антилопа для хижины. Повара будут довольны." }
    { key: "#hunter_antelope_disease_risk", text: "Тут пахнет болезнью. Даже стада держатся подальше." }
    { key: "#hunter_antelope_no_food_in_city", text: "Амбары пусты? Тогда мне лучше принести жирную антилопу." }
    { key: "#hunter_antelope_city_have_no_army", text: "Нет фортов? Один набег — и город обречён, как загнанная газель." }
    { key: "#hunter_antelope_need_workers", text: "Нужно больше рук. Я один все котлы дичью не наполню." }
    { key: "#hunter_antelope_gods_are_angry", text: "Боги злятся. И стада беспокойны." }
    { key: "#hunter_antelope_city_is_bad", text: "Фараон нами недоволен. Добром это не кончится." }
    { key: "#hunter_antelope_much_unemployment", text: "Слишком много бездельников. Хоть охота кого-то кормит." }
    { key: "#hunter_antelope_low_entertainment", text: "Праздников давно не было. Пир с антилопой всех бы взбодрил." }
    { key: "#hunter_antelope_city_is_good", text: "Этот город хороший! Рядом отличные охотничьи угодья." }
    { key: "#hunter_antelope_city_is_amazing", text: "Лучший город, для которого я охотился. Антилопы сами прыгают в котёл!" }

    { key: "#hunter_birds_investigate", text: "Перья в камышах... здесь кормилась стая." }
    { key: "#hunter_birds_chase", text: "Взлетели! Мои стрелы кое-кого собьют." }
    { key: "#hunter_birds_hunting", text: "Эти птицы хитрые!" }
    { key: "#hunter_birds_back", text: "Эти птицы готовы к жарке!" }
    { key: "#hunter_birds_reroute_packed", text: "Сеть с птицами тяжёлая, путь не тот. Найду другую дорогу назад." }
    { key: "#hunter_birds_look_packed", text: "Нужна свободная тропа к хижине с этой добычей." }
    { key: "#hunter_birds_unloading", text: "Свежая птица для хижины. Повара будут заняты." }
    { key: "#hunter_birds_disease_risk", text: "Тут пахнет болезнью. Даже птицы держатся подальше." }
    { key: "#hunter_birds_no_food_in_city", text: "Амбары пусты? Тогда мне лучше принести полный мешок птиц." }
    { key: "#hunter_birds_city_have_no_army", text: "Нет фортов? Один набег — и город беспомощен, как птица на земле." }
    { key: "#hunter_birds_gods_are_angry", text: "Боги злятся. И стаи беспокойны." }
    { key: "#hunter_birds_low_entertainment", text: "Праздников давно не было. Пир с жареной птицей всех бы взбодрил." }
    { key: "#hunter_birds_city_is_good", text: "Этот город хороший! Рядом отличные болота для охоты на птиц." }
    { key: "#hunter_birds_city_is_amazing", text: "Лучший город, для которого я охотился. Птицы сами летят в котёл!" }

    { key: "#lumberjack_hunting", text: "Я отправляюсь на тяжёлый день лесозаготовок." }
    { key: "#lumberjack_back", text: "Эта древесина будет хорошо использована, я уверен." }
    { key: "#lumberjack_disease_risk", text: "В городе лихорадка. С дрожащими руками топор не удержать." }
    { key: "#lumberjack_no_food_in_city", text: "Пустые амбары? Голодный дровосек рубит криво." }
    { key: "#lumberjack_city_have_no_army", text: "Нет фортов? Один набег — и эти деревья станут дровами для захватчиков." }
    { key: "#lumberjack_gods_are_angry", text: "Боги хмурятся. Даже хороший кедр коробится под их взглядом." }
    { key: "#lumberjack_low_entertainment", text: "Фестивалей давно не было. Даже дровосекам нужен день без топора." }
    { key: "#lumberjack_city_is_good", text: "Город крепкий! Хорошему лесу — хорошие основы." }
    { key: "#lumberjack_city_is_amazing", text: "Лучший город, для которого я рубил. Эти балки будут стоять вечно!" }

    { key: "#musician_city_heath_too_low", text: "Если здоровье не улучшится в этом городе, я буду играть только похоронные песни." }
    { key: "#musician_no_food_in_city", text: "Я бы пела за еду, но в этом городе недостаточно еды." }
    { key: "#musician_city_not_safety_workers_leaving", text: "Может быть, я могла бы бить захватчиков по голове своим систрумом. Город не очень хорошо защищён." }
    { key: "#musician_need_workers", text: "Все мои выступления - соло. В этом городе недостаточно работников." }
    { key: "#musician_gods_are_angry", text: "Надеюсь, моя музыка успокаивает богов. Их гнев может вскоре обрушиться на нас." }
    { key: "#musician_city_is_bad_reputation", text: "Наша ужасная репутация может спровоцировать нападение!" }
    { key: "#musician_much_unemployments", text: "В последний раз говорю, я не нанимаю больше подсобников! Так много людей ищет работу." }
    { key: "#musician_no_entertainment", text: "Даже артист любит развлекаться! Здесь недостаточно чем заняться." }
    { key: "#musician_no_entertainment_need", text: "Даже артист любит развлекаться! Здесь недостаточно чем заняться." }
    { key: "#musician_city_not_bad", text: "Этот город мог бы быть намного хуже, полагаю." }
    { key: "#musician_city_is_good", text: "Надеюсь, мы продолжим создавать прекрасную музыку в этом городе надолго." }
    { key: "#musician_i_like_festivals", text: "Эти фестивали великолепны! Все подпевают." }

    { key: "#juggler_disease_in_city", text: "Я никогда не видел столько больных. Надеюсь, чумы не будет." }
    { key: "#juggler_city_low_sentiment", text: "Трудно ловить булавы, когда корчит от голода." }
    { key: "#juggler_city_not_safety_workers_leaving", text: "Может, кину булавы во врага, если нападут. Больше город почти ничто не защищает." }
    { key: "#juggler_salary_too_low", text: "Вакансий полно! Интересно, смогу ли жонглировать несколькими работами." }
    { key: "#juggler_gods_are_angry", text: "Жду худшего. Боги, должно быть, думают, что мы о них забыли." }
    { key: "#juggler_city_verylow_sentiment", text: "У этого города репутация хуже моей. Надеюсь, нас не атакуют." }
    { key: "#juggler_much_unemployments", text: "Хотел бы, чтобы в городе было больше работы. Мои зрители не могут мне платить." }
    { key: "#juggler_low_entertainment", text: "Я могу жонглировать лишь до определённого предела. Хотел бы, чтобы в городе было больше артистов." }
    { key: "#juggler_city_is_good", text: "Этот город не так уж плох." }
    { key: "#juggler_city_is_amazing", text: "Нет места, где я предпочел бы жонглировать." }
    { key: "#juggler_i_like_festivals", text: "Обожаю работать на праздниках. Все такие счастливые!" }

    { key: "#senet_disease_in_city", text: "Здоровье людей под угрозой. Риск чумы велик." }
    { key: "#senet_city_low_sentiment", text: "Я голоден как бегемот, но еды почти нет." }
    { key: "#senet_city_not_safety_workers_leaving", text: "Пора учить военное дело. С такой слабой защитой мы в опасности." }
    { key: "#senet_salary_too_low", text: "Нехватка рабочих может серьёзно навредить городу." }
    { key: "#senet_gods_are_angry", text: "По правде говоря, я бы не рискнул так плохо обращаться с богами." }
    { key: "#senet_city_verylow_sentiment", text: "Репутация города в лучшем случае пятнистая. Нас могут атаковать." }
    { key: "#senet_much_unemployments", text: "Для большинства поиск работы здесь — пустая затея, кончающаяся неудачей." }
    { key: "#senet_low_entertainment", text: "Городу пора осознать нехватку развлечений!" }
    { key: "#senet_city_is_good", text: "Я не жалею, что живу здесь." }
    { key: "#senet_city_is_amazing", text: "Этот город захватил моё сердце. Я люблю его!" }
    { key: "#senet_i_like_festivals", text: "Праздничные партии — лучшие. Все хотят сыграть." }


    { key: "#taxman_desease_can_start_at_any_moment", text: "Кажется, болезнь облагает налогом здоровье людей. Молюсь, чтобы чума не поразила." }
    { key: "#taxman_no_food_in_city", text: "Хотел бы я, чтобы люди могли платить свои налоги едой. Я так голоден!" }
    { key: "#taxman_city_have_no_army", text: "Наш город не кажется способным защищаться!" }
    { key: "#taxman_need_more_tax_collectors", text: "Никакое количество налоговых денег не заставит этот город работать гладко. Нам нужно больше работников!" }
    { key: "#taxman_gods_are_angry", text: "Мы должны богам большой долг, и я не хочу быть здесь, когда они придут за ним!" }
    { key: "#taxman_city_is_bad", text: "Я слышал, что вторжение неизбежно, учитывая наше положение в Египте." }
    { key: "#taxman_much_unemployments", text: "В многих из этих домов есть безработные работники! Как можно ожидать, что они будут платить налог?" }
    { key: "#taxman_low_entertainment", text: "Насколько мне нравится собирать налоги, я всё ещё хотел бы увидеть профессиональное развлечение." }
    { key: "#taxman_city_is_good", text: "Жизнь здесь не слишком плоха." }
    { key: "#taxman_city_is_amazing", text: "Я предпочёл бы жить здесь, чем где-либо ещё!" }
    { key: "#taxman_need_workers", text: "Этот город мог бы принести гораздо больше дохода, если бы они просто наняли больше сборщиков налогов." }
    { key: "#taxman_high_taxes", text: "Похоже, чем лучше их дома, тем больше люди ворчат о выплате своей доли." }
    { key: "#taxman_much_pooh_houses", text: "Ненавижу собирать налоги с этих обветшалых домов. Это едва ли стоит моего времени." }

    { key: "#worker_desease_can_start_at_any_moment", text: "Так много людей больны. Я надеюсь, что ситуация не ухудшится." }
    { key: "#worker_no_food_in_city", text: "Я голодаю. Трудно работать на голодный желудок." }
    { key: "#worker_enemies_in_city", text: "Я надеюсь, наши враги не знают, как легко было бы вторгнуться к нам." }
    { key: "#worker_need_workers", text: "Вакансии повсюду! Может быть, я смогу получить работу пожарного!" }
    { key: "#worker_gods_are_angry", text: "Я надеюсь, боги не развяжут свой гнев. " }
    { key: "#worker_city_is_bad", text: "Я слышу, что наш город не имеет хорошей репутации. Мы можем подвергнуться нападению!" }
    { key: "#worker_much_unemployments", text: "Я буду держаться за эту работу изо всех сил. Я знаю многих людей, которые без работы." }
    { key: "#worker_low_entertainment", text: "Всё, что я делаю, это работаю. Больше нечего делать в этом городе." }
    { key: "#worker_city_is_good", text: "Мне здесь нравится, но всегда есть место для улучшения." }
    { key: "#worker_city_is_amazing", text: "Я надеюсь, что буду жить здесь вечно!" }
    { key: "#worker_unused", text: "(не используется)" }
    { key: "#worker_going_to_workplace", text: "Я готов к работе!" }
    { key: "#worker_farm_is_flooded", text: "С полями под водой я сейчас работаю для вечной славы." }

    { key: "#doctor_concerned_about_plague", text: "При столь мрачном здоровье города я занятой человек. Тем не менее, угрожает чума." }
    { key: "#doctor_no_food_in_city", text: "Быть голодным всё время для меня нехорошо." }
    { key: "#doctor_defenses_are_weak", text: "Я бы посоветовал этому городу усилить свою оборону, чтобы наши враги не нанесли нам ущерб." }
    { key: "#doctor_defenses_weak", text: "Я бы посоветовал этому городу усилить свою оборону, чтобы наши враги не нанесли нам ущерб." }
    { key: "#doctor_need_more_workers", text: "Я видел многих работников, доведённых до предела. Этому городу не помешало бы больше сотрудников." }
    { key: "#doctor_gods_are_angry", text: "Я не думаю, что мы проявляем достаточно уважения к богам. Это ужасно рискованное поведение." }
    { key: "#doctor_reputation_is_low", text: "Наша низкая репутация приглашает других атаковать." }
    { key: "#doctor_unemployment_is_high", text: "Сидеть без дела в ожидании работы вредно для здоровья наших людей!" }
    { key: "#doctor_low_entertainment", text: "У меня были люди, которые приходили на осмотры просто потому, что им больше нечего было делать!" }
    { key: "#doctor_city_is_ok", text: "Этот город достаточно хорош, полагаю." }
    { key: "#doctor_city_is_the_best", text: "Я не могу представить более здоровое место для жизни." }
    { key: "#doctor_plague_could_strike_us_dead", text: "Чума может поразить нас в любой момент!" }

    { key: "#water_desease_can_start_at_any_moment", text: "Я боюсь заходить в некоторые районы. Люди больны, и я не хочу ничего подхватить." }
    { key: "#water_no_food_in_city", text: "Я слаб от голода. Я почти падаю под тяжестью всей этой воды." }
    { key: "#water_city_have_no_army", text: "Похоже, что граждане должны будут защищать этот город, если он подвергнется нападению." }
    { key: "#water_need_workers", text: "Работы, работы повсюду, и ни одного работника, чтобы их заполнить." }
    { key: "#water_gods_are_angry", text: "Если бы я был богом, я бы не был доволен таким отсутствием внимания ко мне в этом городе." }
    { key: "#water_city_is_bad", text: "Я слышу, что другие города смеются над нами и планируют вторжение." }
    { key: "#water_much_unemployments", text: "Я вижу много людей без работы, когда делаю свои доставки." }
    { key: "#water_low_entertainment", text: "Ношение воды - не развлечение. Я бы хотел, чтобы у нас были настоящие развлечения здесь." }
    { key: "#water_city_is_good", text: "Мне нравится жить здесь, но если бы я управлял городом, я бы сделал некоторые вещи по-другому." }
    { key: "#water_city_is_amazing", text: "Нет лучшего места на этой земле." }

    { key: "#osiris_city_low_health", text: "Город наводнён больными людьми. Надеюсь, чума не вспыхнет." }
    { key: "#osiris_no_food_in_city", text: "Ни один жрец Осириса не должен страдать от голода!" }
    { key: "#osiris_city_not_safety", text: "Наш город почти беззащитен. Надеюсь, никто не нападёт." }
    { key: "#osiris_need_workers", text: "Без работников мы не сможем воздать Осирису уважение, которого он заслуживает." }
    { key: "#osiris_gods_are_angry", text: "Осирис - не единственный бог, разгневанный пренебрежением." }
    { key: "#osiris_low_sentiment", text: "Наш город - посмешище Египта. Мы созрели для нападения." }
    { key: "#osiris_much_unemployments", text: "Безработица - серьёзная проблема в этом городе. Надеюсь, скоро откроются новые рабочие места." }
    { key: "#osiris_low_entertainment", text: "Даже жрецу нужно больше, чем молитвы, чтобы развлечься." }
    { key: "#osiris_city_is_good", text: "Этот город адекватен." }
    { key: "#osiris_city_is_amazing", text: "Осирис гордится тем, что ему поклоняются в таком прекрасном городе." }
    { key: "#osiris_god_love_festival", text: "Фестивали согревают сердце Осириса." }
    { key: "#osiris_city_low_mood", text: "Осирис мог бы наказать город за его пренебрежение низким разливом." }
    { key: "#osiris_disease_in_city", text: "Болезнь ходит по улицам. Осирис смотрит на живых и мёртвых." }
    { key: "#osiris_need_entertainment", text: "Немного музыки поднимет и молитвы, и дух." }

    { key: "#ra_city_low_health", text: "Люди, приходящие в храм, не выглядят здоровыми. Надеюсь, болезнь не обострится." }
    { key: "#ra_no_food_in_city", text: "У меня недостаточно еды, чтобы накормить Ра или себя!" }
    { key: "#ra_city_not_safety", text: "Хотел бы я, чтобы защита нашего города зависела от Ра. Не думаю, что этот город хорошо с этим справляется." }
    { key: "#ra_need_workers", text: "Надеюсь, этот город скоро найдёт больше работников. Услуги могут скоро пострадать." }
    { key: "#ra_gods_are_angry", text: "Этому городу следовало бы проявить больше уважения к богам." }
    { key: "#ra_low_sentiment", text: "Репутация важна. Без неё город склонен к враждебному захвату." }
    { key: "#ra_much_unemployments", text: "Я никогда не слышал, чтобы больше людей спрашивали у Ра, получат ли они наконец работу." }
    { key: "#ra_low_entertainment", text: "Мне нужно больше развлечений. Угождать Ра весь день нелегко, и мне нужно расслабиться." }
    { key: "#ra_city_is_good", text: "У меня нет серьёзных жалоб на этот город." }
    { key: "#ra_city_is_amazing", text: "Единственное место лучше этого города - Поле тростника." }
    { key: "#ra_god_love_festival", text: "Ра любит видеть своих людей во время фестиваля." }
    { key: "#ra_city_low_mood", text: "Наш город - позор для остального королевства." }
    { key: "#ra_disease_in_city", text: "Болезнь распространяется под солнцем Ра. Храмы должны помочь." }
    { key: "#ra_need_entertainment", text: "Даже жрецам Ра нужно отвлечение после долгих дней ритуалов." }

    { key: "#ptah_city_low_health", text: "Плохое здоровье может привести к чуме, если ничего не сделать с условиями в городе." }
    { key: "#ptah_no_food_in_city", text: "Урчание моего пустого желудка отвлекает меня от моих обязанностей перед Птахом." }
    { key: "#ptah_city_not_safety", text: "Наша дырявая оборона будет бесполезна, если кто-то решит нас атаковать." }
    { key: "#ptah_need_workers", text: "Птах опечален, видя, как промышленность простаивает из-за нехватки работников." }
    { key: "#ptah_gods_are_angry", text: "Боги могут наложить справедливое возмездие, если город продолжит игнорировать их." }
    { key: "#ptah_low_sentiment", text: "Наша дурная слава может поощрить захватчиков." }
    { key: "#ptah_much_unemployments", text: "Птах желает, чтобы все безработные в городе могли найти продуктивную работу." }
    { key: "#ptah_low_entertainment", text: "Я люблю хорошо провести время, как и любой другой. Хотел бы я, чтобы в этом городе было больше артистов." }
    { key: "#ptah_city_is_good", text: "У этого города есть свои проблемы, но это хорошее место для жизни." }
    { key: "#ptah_city_is_amazing", text: "Это лучше всего созданный город во всём Египте!" }
    { key: "#ptah_god_love_festival", text: "Птах знает, что праздники делают работников счастливее." }
    { key: "#ptah_city_low_mood", text: "Направляющая рука Птаха может сделать лишь так много. Промышленности в этом городе нужно больше работников!" }
    { key: "#ptah_disease_in_city", text: "Чума угрожает мастерским. Птах не выкует здоровье из пренебрежения." }
    { key: "#ptah_need_entertainment", text: "Ремесленникам и жрецам нужно больше, чем труд и молитва." }

    { key: "#seth_city_low_health", text: "Чума может сеять хаос в городе, если здоровье не улучшится." }
    { key: "#seth_no_food_in_city", text: "Весь день я борюсь со своим голодом. Мне нужно больше еды." }
    { key: "#seth_city_not_safety", text: "Нам придётся полагаться на Сета, чтобы защитить нас в бою. Город не готов защищаться." }
    { key: "#seth_need_workers", text: "Услуги страдают, потому что не могут быть найдены работники!" }
    { key: "#seth_gods_are_angry", text: "Этот город должен прекратить провоцировать гнев богов своим бездействием." }
    { key: "#seth_low_sentiment", text: "Мы скоро можем узнать, как мало другие думают о нашем городе, когда они ворвутся и уничтожат его." }
    { key: "#seth_much_unemployments", text: "Легионы безработных забивают улицы." }
    { key: "#seth_low_entertainment", text: "Трудно поверить, насколько скучно здесь!" }
    { key: "#seth_city_is_good", text: "Этот город достаточно подходит для меня." }
    { key: "#seth_city_is_amazing", text: "Этот город не имеет себе равных во всём Египте!" }
    { key: "#seth_god_love_festival", text: "Даже воинам Сета нужен случайный фестиваль." }
    { key: "#seth_city_low_mood", text: "Слава на горизонте! Враги быстро приближаются к городу." }
    { key: "#seth_disease_in_city", text: "Болезнь ослабляет воинов. Сет не защитит больной город в одиночку." }
    { key: "#seth_need_entertainment", text: "Даже жрецам Сета нужно больше, чем учения и знамения." }

    { key: "#bast_city_low_health", text: "Бастет плачет, видя столько больных людей. Надеюсь, чума не нанесёт удар." }
    { key: "#bast_no_food_in_city", text: "Трудно получить достаточно еды в этом городе. Голод поражает всех." }
    { key: "#bast_city_not_safety", text: "Скорбная оборона нашего города приглашает наших врагов атаковать нас." }
    { key: "#bast_need_workers", text: "Наш город не может нормально функционировать с таким количеством вакансий." }
    { key: "#bast_gods_are_angry", text: "Боги отворачиваются от этого города. Мы должны проявить к ним больше уважения." }
    { key: "#bast_low_sentiment", text: "Репутация города ужасна. Вторжение может произойти в любое время." }
    { key: "#bast_much_unemployments", text: "Даже Бастет не может облегчить сердца столь многих безработных людей." }
    { key: "#bast_low_entertainment", text: "Бастет в ужасе от отсутствия развлечений в этом городе." }
    { key: "#bast_need_entertainment", text: "Что делать жрице? Здесь так мало отвлечений." }
    { key: "#bast_city_is_good", text: "Этот город - неплохое место для жизни." }
    { key: "#bast_city_is_amazing", text: "Этот город величайший!" }
    { key: "#bast_god_love_festival", text: "Бастет любит хороший фестиваль." }
    { key: "#bast_city_low_mood", text: "Люди в городе глубоко несчастны. Они могут скоро обратиться к преступности." }
    { key: "#bast_disease_in_city", text: "Бастет даёт мне силу лечить больных, прежде чем они распространят свою болезнь." }

    { key: "#figure_antelope_hunter", text: "Охотник на антилоп" }
    { key: "#figure_antelope_hunter_javelin", text: "Дротик охотника" }
    { key: "#figure_birds_hunter", text: "Охотник на птиц" }
    { key: "#figure_funeral_walker", text: "Похоронный прохожий" }
    { key: "#figure_mummy", text: "Мумия" }
    { key: "#mummy_risen", text: "Печать сломана. Я снова иду." }
    { key: "#mummy_walks_streets", text: "Эти улицы узнают проклятие." }
    { key: "#mummy_attacking", text: "Плоть мягка. Бинты помнят, как бить." }
    { key: "#mummy_disease_risk", text: "Ваш город уже пахнет гробницей. Мне здесь уютно." }
    { key: "#mummy_no_food_in_city", text: "Пустые амбары? Живые голодают — мёртвые терпят." }
    { key: "#mummy_city_have_no_army", text: "Нет фортов? Тогда ничто не стоит между мной и вашими домами." }
    { key: "#mummy_need_workers", text: "Так мало работников... и так много ещё пустых гробниц." }
    { key: "#mummy_gods_are_angry", text: "Боги отворачиваются. Идеальная погода для проклятия." }
    { key: "#mummy_city_is_bad", text: "Милость фараона гаснет. Мои бинты туже от радости." }
    { key: "#mummy_much_unemployment", text: "Праздные руки? Праздные души? Мне пригодятся и те, и другие." }
    { key: "#mummy_low_entertainment", text: "Нет праздников? Тогда мой парад придётся кстати." }
    { key: "#mummy_city_is_good", text: "Аккуратный город. Жаль, что ему суждено обернуться прахом." }
    { key: "#mummy_city_is_amazing", text: "Какая слава! Я буду бродить по каждой великолепной улице." }
    { key: "#figure_pharaoh", text: "Фараон" }
    { key: "#hunt_bird_birds_are_wily", text: "Эти птицы хитрые!" }
    { key: "#hunt_bird_birds_ready_for_roasting", text: "Эти птицы готовы к жарке!" }

    { key:"#goods_are_finished", text: "Мои припасы продались как горячие пирожки! Я возвращаюсь на базар за ещё." }
    { key:"#we_are_selling_goods", text: "Я стараюсь изо всех сил давать людям то, что они хотят." }
    { key:"#seller_city_has_low_health", text: "Люди болеют — трудно торговать, когда никто не выходит из дома." }
    { key:"#seller_no_food_in_city", text: "Пустые полки и пустые желудки. Что мне продавать?" }
    { key:"#seller_city_have_no_army", text: "Нет фортов? Налётчики ограбят базар раньше, чем я закончу обход." }
    { key:"#seller_much_unemployments", text: "Праздные люди толпятся, но кошельки у них пусты." }
    { key:"#seller_gods_are_angry", text: "Боги выглядят сердитыми. Даже лучшие сделки их не умилостивят." }
    { key:"#seller_city_is_bad_reputation", text: "Репутация города так низка, что покупатели не верят ценам." }
    { key:"#seller_too_much_unemployments", text: "Слишком много безработных. Голодные — плохие покупатели." }
    { key:"#seller_low_entertainment", text: "Давно не было праздника. Парад привёл бы покупателей к моим корзинам." }
    { key:"#seller_city_is_good", text: "Город неплох — короткие улицы и постоянные покупатели." }
    { key:"#seller_city_is_amazing", text: "Лучший город для торговли! Корзины опустошаются сами." }


    { key: "#scriber_dicease_can_start", text: "Люди больны. Мои медицинские папирусы говорят мне, что болезнь может вскоре перерасти в чуму!" }
    { key: "#scriber_these_festivals", text: "Эти праздники! Я читал о более пышных — нам бы ещё один." }
    { key: "#scriber_plague_could_break_out", text: "Люди больны. Мои медицинские папирусы говорят мне, что болезнь может вскоре перерасти в чуму!" }
    { key: "#scriber_no_food_in_city", text: "Я голодаю. Трудно поднимать мои свитки на голодный желудок." }
    { key: "#scriber_defenses_are_weak", text: "Даже самый простой враг смог бы пройти через нашу оборону!" }
    { key: "#scriber_need_more_workers", text: "Если вскоре не прибудет больше работников, город наверняка пострадает." }
    { key: "#scriber_gods_are_angry", text: "Литература изобилует историями о разгневанных богах и их мести." }
    { key: "#scriber_reputation_is_low", text: "История показывает, что такой город, как наш, заплатит серьёзные последствия за свою плохую репутацию." }
    { key: "#scriber_much_unemployments", text: "В городе много безработных. По крайней мере, у них много времени для чтения." }
    { key: "#scriber_high_unemployment", text: "В городе много безработных. По крайней мере, у них много времени для чтения." }
    { key: "#scriber_low_entertainment", text: "Иногда мои глаза хотят отдохнуть на чём-то другом, кроме иероглифов. Я хочу увидеть шоу!" }
    { key: "#scriber_city_is_ok", text: "Этот город сравним с другими, о которых я читал." }
    { key: "#scriber_city_is_amazing", text: "Этот город - лучший, который когда-либо знала история!" }

    { key: "#teacher_festival_info", text: "Праздники учат не хуже папируса — городу бы ещё один." }
    { key: "#teacher_low_entertainment", text: "Шоу давно не было. Даже ученики устали от одних иероглифов." }
    { key: "#teacher_desease_can_start_at_any_moment", text: "Болезнь на улицах. Трудно учить, когда дети в лихорадке." }
    { key: "#teacher_no_food_in_city", text: "Пустые амбары? Голодные ученики плохо учатся." }
    { key: "#teacher_city_not_safety", text: "Нет фортов? Школы — слабое укрытие от захватчиков." }
    { key: "#teacher_need_workers", text: "Нужно больше работников — одно образование все места не закроет." }
    { key: "#teacher_gods_are_angry", text: "Боги злятся. Даже мудрейшие тексты предупреждают об их гневе." }
    { key: "#teacher_low_rating", text: "Наше положение у фараона плохое. История не будет милостива." }
    { key: "#teacher_much_unemployments", text: "Столько безработных. По крайней мере, есть время учиться." }
    { key: "#teacher_city_is_good", text: "В этом городе хорошо учиться и учить." }
    { key: "#teacher_city_much_better", text: "Здесь гораздо лучше, чем в городах, о которых я читал." }
    { key: "#teacher_city_is_amazing", text: "Лучший город, где я учил. Эти ученики напишут историю!" }

    { key: "#tomb_artisan_ready", text: "Глина и краска готовы. Пора украшать гробницу!" }
    { key: "#tomb_artisan_going_to_work", text: "К гробнице — стены ждут цвета." }
    { key: "#tomb_artisan_decorating", text: "Кисть ровнее. Эти стены будут говорить вечно." }
    { key: "#tomb_artisan_return_home", text: "Пока всё. Обратно в гильдию." }
    { key: "#tomb_artisan_disease_risk", text: "Лихорадка в шахтах. Трудно писать дрожащими руками." }
    { key: "#tomb_artisan_no_food_in_city", text: "Пустые амбары? Голодный мастер рисует кривые линии." }
    { key: "#tomb_artisan_city_have_no_army", text: "Нет фортов? Один набег — и гробницы разграбят." }
    { key: "#tomb_artisan_gods_are_angry", text: "Боги злятся. Даже священная краска может треснуть." }
    { key: "#tomb_artisan_low_entertainment", text: "Праздников давно не было. Даже живописцам гробниц нужен свет дня." }
    { key: "#tomb_artisan_city_is_good", text: "Крепкий город! Достойные гробницы для достойных." }
    { key: "#tomb_artisan_city_is_amazing", text: "Лучший город, для которого я писал. Эти стены вечны!" }

    { key: "#tomb_robber_gold_should_be_for_living", text: "Золото в гробницах? Оно должно быть для живых!" }
    { key: "#tomb_robber_just_think_of_the_fortune", text: "Подумай только о состоянии, что ждёт в той гробнице!" }
    { key: "#tomb_robber_tax_too_high", text: "Налоги берут у вас — я беру у мёртвых!" }
    { key: "#tomb_robber_wages_too_low", text: "Зарплата мизерная? Гробницы платят лучше честной работы." }
    { key: "#tomb_robber_no_jobs", text: "Нет честной работы? Ладно. Ограбление гробниц кормит." }
    { key: "#tomb_robber_no_food_in_city", text: "Пустые амбары? Золото всё равно наполняет карманы." }
    { key: "#tomb_robber_city_have_no_army", text: "Нет фортов? Лёгкие ночи среди гробниц." }
    { key: "#tomb_robber_gods_are_angry", text: "Боги злятся? Хорошая ширма — вините небо, не меня." }
    { key: "#tomb_robber_low_entertainment", text: "Нет праздников? Грабёж гробниц — моё развлечение." }
    { key: "#tomb_robber_city_is_good", text: "Хороший город. Хорошие гробницы облегчить." }
    { key: "#tomb_robber_city_is_amazing", text: "Лучший город для грабежа — тугие гробницы повсюду!" }

    { key: "#dentist_concerned_about_plague", text: "Люди так обеспокоены заражением чумой, что пренебрегают своими зубами." }
    { key: "#dentist_no_food_in_city", text: "Я так мало ел в последнее время... какая печальная трата идеальных зубов." }
    { key: "#dentist_defenses_are_weak", text: "Оборона города полна пробелов. Наши враги могли бы сделать с нами всё, что захотят." }
    { key: "#dentist_need_more_workers", text: "Рабочая сила этого города как рот старика. Так много дыр, которые нужно заполнить!" }
    { key: "#dentist_gods_are_angry", text: "Я беспокоюсь о коренных зубах этого города - я имею в виду морали! Нам нужно проявить больше уважения к богам." }
    { key: "#dentist_reputation_is_low", text: "Наша репутация гнилая. Мы можем быть атакованы." }
    { key: "#dentist_much_unemployments", text: "Я никогда раньше не видел столько людей без работы!" }
    { key: "#dentist_low_entertainment", text: "Мне скучно! Думаю, я почищу зубы снова." }
    { key: "#dentist_city_is_ok", text: "Этот город нормальный. Всего несколько полостей!" }
    { key: "#dentist_city_is_amazing", text: "У этого города самая яркая улыбка во всём Египте." }

    { key: "#zookeeper_danger_of_plague", text: "Чума на улицах? Не рискну принести болезнь к животным." }
    { key: "#zookeeper_no_food_in_city", text: "Амбары пусты, а клетки всё равно нужно кормить. Так долго не протянем." }
    { key: "#zookeeper_defenses_are_weak", text: "Враги у ворот? Держите клетки на замке, а посетителей — дома." }
    { key: "#zookeeper_need_more_workers", text: "Вакансий полно — даже зоопарку нужны ещё смотрители." }
    { key: "#zookeeper_gods_are_angry", text: "Злые боги делают зверей беспокойными. Нужно больше уважения." }
    { key: "#zookeeper_reputation_is_low", text: "Репутация города дика, как голодный лев. Нас могут атаковать." }
    { key: "#zookeeper_high_unemployment", text: "Столько праздных рук. Хоть животные не жалуются на сверхурочные." }
    { key: "#zookeeper_low_entertainment", text: "Праздников давно не было. Зоопарк — единственное зрелище в городе." }
    { key: "#zookeeper_city_is_ok", text: "Город вполне нормальный — животные довольны, и я тоже." }
    { key: "#zookeeper_city_is_amazing", text: "Лучший город для смотрителя. Даже львы мурлычут за фараона!" }

    { key: "#warship_well_fight_to_the_death", text: "Будем биться насмерть! За фараона и реку!" }
    { key: "#warship_enemy_is_too_much_for_us", text: "Этот враг нам не по силам. Отступаем к пристани!" }
    { key: "#warship_enemies_coming_this_way", text: "Враги идут сюда! Готовьте лучников!" }
    { key: "#warship_ready_to_attack_invaders", text: "Готовы атаковать захватчиков. Нил наш." }
    { key: "#warship_ready_if_foes_come", text: "Готовы, если появятся враги. Корпус крепок." }

    { key: "#transport_must_protect_our_ship", text: "Нужно защитить наш корабль и войска на борту." }
    { key: "#transport_enemy_is_here", text: "Враг здесь! Охраняйте транспорт!" }
    { key: "#transport_were_prepared", text: "Мы готовы. Войска могут сесть по приказу." }
    { key: "#transport_ready_if_need_arises", text: "Готовы, если понадобится. Солдаты фараона ждут." }

    { key: "#embalmer_concerned_about_plague", text: "Судя по количеству больных людей в этом городе, у меня скоро будут заняты руки!" }
    { key: "#embalmer_no_food_in_city", text: "Я голодаю. Вскоре я буду худее мумии!" }
    { key: "#embalmer_defenses_weak", text: "Город не надёжно завёрнут в оборону. Враг мог бы легко победить нас." }
    { key: "#embalmer_need_more_workers", text: "Если бы я когда-нибудь хотел оставить бальзамирование, сейчас мой шанс. Так много вакансий!" }
    { key: "#embalmer_gods_are_angry", text: "Боги могут вскоре разрушить наш город, если мы не проявим к ним больше уважения." }
    { key: "#embalmer_reputation_is_low", text: "Плохая репутация города может быть смертью для нас всех. Мы можем быть атакованы в любой момент." }
    { key: "#embalmer_unemployment_is_high", text: "Когда я вижу столько людей без работы, это заставляет меня радоваться, что у меня есть работа." }
    { key: "#embalmer_low_entertainment", text: "Этот город мёртв, как и тела, с которыми я работаю весь день. Хотел бы я, чтобы город был жив развлечениями." }
    { key: "#embalmer_city_is_ok", text: "Я мог бы также жить здесь. Это примерно так же хорошо, как где угодно ещё." }
    { key: "#embalmer_city_is_the_best", text: "Мне действительно жаль моих клиентов. Они не здесь, чтобы наслаждаться этим невероятным городом!" }
    { key: "#embalmer_health_worsening", text: "Здоровье, кажется, ухудшается по всему городу." }

    { key: "#drunkard_need_drink", text: "Я высох, как пустыня. Пора выпить!" }
    { key: "#drunkard_going_to_tavern", text: "Дом сенет, я иду! Без меня не начинайте." }
    { key: "#drunkard_time_for_beer", text: "Ах, пиво! Единственная река, в которой не жалко утонуть." }
    { key: "#drunkard_feeling_dizzy", text: "Улица плывёт. Или это я?" }
    { key: "#drunkard_oh_my_stomach", text: "Ух... живот. Слишком много пива, слишком мало ума." }
    { key: "#drunkard_going_home", text: "Домой... если вспомню, какая дверь моя." }
    { key: "#drunkard_disease_risk", text: "Все болеют. Пиво — единственное лекарство, которому я верю." }
    { key: "#drunkard_no_food_in_city", text: "Еды в городе нет? Ну, пиво — тоже еда, если прищуриться." }
    { key: "#drunkard_city_have_no_army", text: "Нет фортов? Если набегут — спрячьте меня за кувшином пива." }
    { key: "#drunkard_need_workers", text: "Мало рабочих? Наймите меня — буду носить пиво." }
    { key: "#drunkard_gods_are_angry", text: "Боги злятся. Налейте им кружку — может, угомонятся." }
    { key: "#drunkard_city_is_bad", text: "Репутация города хуже моего похмелья." }
    { key: "#drunkard_much_unemployment", text: "Столько бездельников. Идеальная компания для выпивки!" }
    { key: "#drunkard_low_entertainment", text: "Праздников нет? Тогда дом сенет — единственное шоу в городе." }
    { key: "#drunkard_city_is_good", text: "Город ничего. До пива близко, домой — далеко." }
    { key: "#drunkard_city_is_amazing", text: "Лучший город для любителя кружки! Пусть кувшины не пустеют." }

    { key: "#magistrate_i_hope_we_are_ready", text: "Надеюсь, я заслужу похоронную процессию, когда придёт время." }
    { key: "#magistrate_no_criminals_in_city", text: "В суде всё спокойно. Здесь нет преступлений." }
    { key: "#magistrate_all_good_in_city", text: "Я рассматривал только мелкие дела. Ничего слишком серьёзного!" }
    { key: "#magistrate_streets_still_arent_safety", text: "Я едва могу справиться с моей нагрузкой дел, но улицы всё ещё небезопасны." }
    { key: "#magistrate_disease_in_city", text: "Условия здоровья в этом городе преступны. Чума - наказание, которое соответствует преступлению." }
    { key: "#magistrate_no_food_in_city", text: "Я так голоден, хорошая еда купит вам любой приговор, который вы хотите." }
    { key: "#magistrate_city_not_safety", text: "Какая скорбная оборона! Наши враги могут просто войти в город и захватить его." }
    { key: "#magistrate_need_workers", text: "Я никогда раньше не видел столько вакансий!" }
    { key: "#magistrate_gods_are_angry", text: "Боги признают нас виновными в пренебрежении, если мы не начнём уделять им больше внимания." }
    { key: "#magistrate_city_bad_reputation", text: "Наш город оценивается среди худших в королевстве. Я боюсь исполнения нашего наказания." }
    { key: "#magistrate_much_unemployments", text: "У безработных людей слишком много времени на руках, и это опасно." }
    { key: "#magistrate_no_entertainment_need", text: "Этот город виновен в плохих развлекательных возможностях!" }
    { key: "#magistrate_city_not_bad", text: "Этот город сбалансирован: ничего слишком хорошего, но ничего слишком плохого." }
    { key: "#magistrate_city_is_amazing", text: "Я считаю, что этот город лучший." }
    { key: "#magistrate_not_used", text: "(не используется)" }
    { key: "#magistrate_need_embalmers", text: "Надеюсь, я заслужу похоронную процессию, когда придёт время." }
    { key: "#magistrate_courthouse_in_peace", text: "В суде всё спокойно. Здесь нет преступлений." }
    { key: "#magistrate_i_have_only_minor_cases", text: "Я рассматривал только мелкие дела. Ничего слишком серьёзного!" }
    { key: "#magistrate_i_am_overwhelmed", text: "Я едва могу справиться с моей нагрузкой дел, но улицы всё ещё небезопасны." }

    { key: "#goto_site_of_event", text: "Перейти к месту события" }

    { key: "#hold_festival_to", text: "Провести фестиваль" }
    { key: "#god_osiris", text: "Осирис" }
    { key: "#god_ra", text: "Ра" }
    { key: "#god_ptah", text: "Птах" }
    { key: "#god_seth", text: "Сет" }
    { key: "#god_bast", text: "Бастет" }

    { key: "#god_to_osiris", text: "Осирису" }
    { key: "#god_to_ra", text: "Ра" }
    { key: "#god_to_ptah", text: "Птаху" }
    { key: "#god_to_seth", text: "Сету" }
    { key: "#god_to_bast", text: "Бастет" }

    // group 153
    { key:"#difficulty_settings", text: "Настройки сложности" }
    { key:"#difficulty_row_difficulty", text: "Сложность" }
    { key:"#difficulty_row_gods", text: "Эффекты богов" }
    { key:"#difficulty_right_click_to_continue", text: "Правый клик для продолжения" }

    { key:"#difficulty_very_easy", text: "Очень легко" }
    { key:"#difficulty_easy", text: "Легко" }
    { key:"#difficulty_normal", text: "Нормально" }
    { key:"#difficulty_hard", text: "Сложно" }
    { key:"#difficulty_very_hard", text: "Очень сложно" }

    { key:"#difficulty_gods_effects_off", text: "Эффекты богов ВЫКЛ" }
    { key:"#difficulty_gods_effects_on", text: "Эффекты богов ВКЛ" }

    // overlays. tooltips for buildings. group 66
    // bazaar access (food stocks)
    { key: "#food_stocks_not_provided", text: "Эта хижина добывает себе еду..." }
    { key: "#food_stocks_none", text: "В этом доме нет запасов еды" }
    { key: "#food_stocks_low", text: "Этот дом скоро съест свои ограниченные запасы еды" }
    { key: "#food_stocks_medium", text: "У этого дома есть запасы еды минимум на предстоящий месяц" }
    { key: "#food_stocks_high", text: "У этого дома нет проблем с получением еды, необходимой для выживания" }

    { key: "#beer_stocks_none", text: "В этом доме нет запасов пива" }
    { key: "#beer_stocks_low", text: "Этот дом скоро израсходует свои ограниченные запасы пива" }
    { key: "#beer_stocks_medium", text: "У этого дома есть запасы пива минимум на предстоящий месяц" }
    { key: "#beer_stocks_high", text: "У этого дома нет проблем с получением необходимого пива" }

    // apothecary access
    { key: "#apothecary_access_none", text: "У этого дома нет доступа к аптекарю" }
    { key: "#apothecary_access_high", text: "Мимо этого дома недавно проходил травник. У него будет доступ к аптекарю надолго" }
    { key: "#apothecary_access_medium", text: "У этого дома есть доступ к аптекарю" }
    { key: "#apothecary_access_low", text: "Если травник не пройдёт мимо него скоро, этот дом потеряет доступ к аптекарю" }

    // magistrate access
    { key: "#magistrate_access_none", text: "У этого дома нет доступа к зданию суда" }
    { key: "#magistrate_access_high", text: "Мимо этого дома недавно проходил магистрат. У него будет доступ к зданию суда надолго" }
    { key: "#magistrate_access_medium", text: "У этого дома есть доступ к зданию суда" }
    { key: "#magistrate_access_low", text: "Мимо этого дома давно не проходил магистрат. Он скоро потеряет доступ к зданию суда" }

    // booth access
    { key: "#booth_access_none", text: "У этого дома нет доступа к жонглёру" }
    { key: "#booth_access_high", text: "Мимо этого дома недавно проходил жонглёр. У него будет доступ к жонглёру надолго" }
    { key: "#booth_access_medium", text: "У этого дома есть доступ к жонглёру" }
    { key: "#booth_access_low", text: "Мимо этого дома давно не проходил жонглёр. Он скоро потеряет доступ к жонглёру" }

    // health overlay
    { key: "#health_risk_none", text: "У этого здания нет вероятности болезни." }
    { key: "#health_risk_negligible", text: "Это здание имеет незначительный риск болезни." }
    { key: "#health_risk_some", text: "У этого здания есть некоторый риск болезни." }
    { key: "#health_risk_high", text: "У этого здания есть риск болезни" }
    { key: "#health_diseased", text: "Это здание охвачено болезнью." }

    // malaria risk overlay
    { key: "#malaria_risk_negligible", text: "Это здание имеет незначительный риск малярии." }
    { key: "#malaria_risk_some", text: "У этого здания есть некоторый риск малярии." }
    { key: "#malaria_risk_present", text: "У этого здания есть риск малярии" }
    { key: "#malaria_risk_imminent", text: "У этого здания скоро будет малярия." }
    { key: "#malaria_risk_critical", text: "Риск малярии" }

    // damage overlay
    { key: "#damage_risk_perfect", text: "Это здание в идеальном структурном состоянии" }
    { key: "#damage_risk_negligible", text: "У этого здания незначительный риск обрушения" }
    { key: "#damage_risk_low", text: "У этого здания низкий риск обрушения" }
    { key: "#damage_risk_some", text: "У этого здания есть некоторые структурные дефекты" }
    { key: "#damage_risk_many", text: "У этого здания много структурных дефектов и трещин" }
    { key: "#damage_risk_critical", text: "Это здание нестабильно и, вероятно, скоро обрушится" }

    // fire overlay
    { key: "#fire_risk_none", text: "У этого здания нет вероятности возгорания" }
    { key: "#fire_risk_negligible", text: "Это здание имеет незначительный риск пожара" }
    { key: "#fire_risk_low", text: "У этого здания есть некоторый риск пожара" }
    { key: "#fire_risk_some", text: "У этого здания есть риск пожара" }
    { key: "#fire_risk_high", text: "Это здание - пожарная ловушка" }
    { key: "#fire_risk_critical", text: "Это здание может загореться в любой момент!" }

    // tax income overlay
    { key: "#tax_income_not_registered", text: "Этот дом не зарегистрирован для налогов и поэтому не платит никаких налогов" }
    { key: "#tax_income_none_yet", text: "Налогов с этого дома в этом году пока не собрано." }
    { key: "#tax_income_collected", text: " дебенов собрано в этом году." }

    // entertainment overlay
    { key: "#entertainment_access_none", text: "У этого жилья нет доступа ни к каким развлечениям вообще" }
    { key: "#entertainment_access_barely", text: "У этого жилья едва есть доступ к каким-либо развлечениям" }
    { key: "#entertainment_access_very_limited", text: "У этого жилья очень ограниченный доступ к развлекательным заведениям" }
    { key: "#entertainment_access_limited", text: "У этого жилья ограниченный доступ к развлекательным заведениям" }
    { key: "#entertainment_access_some", text: "У этого жилья есть некоторый доступ к развлекательным заведениям" }
    { key: "#entertainment_access_several", text: "У этого жилья есть доступ к нескольким развлекательным заведениям" }
    { key: "#entertainment_access_reasonable", text: "У этого жилья разумный доступ к развлекательным заведениям" }
    { key: "#entertainment_access_good", text: "У этого жилья хороший доступ к развлекательным заведениям" }
    { key: "#entertainment_access_very_good", text: "У этого жилья очень хороший доступ к развлекательным заведениям" }
    { key: "#entertainment_access_excellent", text: "У этого жилья превосходный доступ к развлекательным заведениям" }
    { key: "#entertainment_access_max", text: "У этого жилья есть доступ ко всем развлечениям, которые оно могло бы желать" }

    // senet house overlay
    { key: "#senet_access_none", text: "У этого дома нет доступа к дому сенета" }
    { key: "#senet_access_high", text: "Мимо этого дома недавно проходил мастер сенета. У него будет доступ к дому сенета надолго" }
    { key: "#senet_access_medium", text: "У этого дома есть доступ к дому сенета" }
    { key: "#senet_access_low", text: "Мимо этого дома давно не проходил мастер сенета. Он скоро потеряет доступ к дому сенета" }

    // zoo overlay
    { key: "#zoo_access_none", text: "У этого дома нет доступа к зоопарку" }
    { key: "#zoo_access_high", text: "Мимо этого дома недавно проходил смотритель зоопарка. У него будет доступ к зоопарку надолго" }
    { key: "#zoo_access_medium", text: "У этого дома есть доступ к зоопарку" }
    { key: "#zoo_access_low", text: "Мимо этого дома давно не проходил смотритель зоопарка. Он скоро потеряет доступ к зоопарку" }
    { key: "#building_removed_zoo", text: "Зоопарк не может работать и был удалён. Город не может производить или импортировать солому либо дичь." }
    { key: "#zoo_info_ok", text: "Экзотические животные со всего мира радуют толпы горожан в зоопарке." }
    { key: "#zoo_info_needs_meat", text: "В этом зоопарке есть смотрители, но нужен запас дичи, прежде чем животные смогут назвать его домом." }
    { key: "#zoo_info_needs_straw", text: "В этом зоопарке есть сотрудники, но без соломы он не может принимать животных." }
    { key: "#zoo_info_no_workers", text: "Люди боятся посещать зоопарк без смотрителей. Пока зоопарк не найдёт сотрудников, он не принесёт району никакой пользы." }
    { key: "#zoo_info_empty_cages", text: "Без животных этот зоопарк - не более чем пустые клетки." }
    { key: "#zoo_info_game_meat", text: "Дичь:" }
    { key: "#zoo_info_straw", text: "Солома:" }
    { key: "#building_needs_game_meat", text: "Этому зданию нужна дичь" }
    { key: "#game_meat_import_trade_route", text: "Постройте охотничий домик или импортируйте дичь." }

    // pavilion overlay
    { key: "#pavilion_access_none", text: "У этого дома нет доступа к танцевальной сцене" }
    { key: "#pavilion_access_high", text: "Мимо этого дома недавно проходил танцор. У него будет доступ к танцевальной сцене надолго" }
    { key: "#pavilion_access_medium", text: "У этого дома есть доступ к танцевальной сцене" }
    { key: "#pavilion_access_low", text: "Мимо этого дома давно не проходил танцор. Он скоро потеряет доступ к танцам" }

    // mortuary overlay
    { key: "#mortuary_access_none", text: "У этого дома нет доступа к моргу" }
    { key: "#mortuary_access_high", text: "Мимо этого дома недавно проходил бальзамировщик. У него будет доступ к моргу надолго" }
    { key: "#mortuary_access_medium", text: "У этого дома есть доступ к моргу" }
    { key: "#mortuary_access_low", text: "Если бальзамировщик не пройдёт мимо него скоро, этот дом потеряет доступ к моргу" }

    // dentist overlay
    { key: "#dentist_access_none", text: "У этого дома нет доступа к кабинету дантиста" }
    { key: "#dentist_access_high", text: "Мимо этого дома недавно проходил дантист. У него будет доступ к дантисту надолго" }
    { key: "#dentist_access_medium", text: "У этого дома есть доступ к дантисту" }
    { key: "#dentist_access_low", text: "Если дантист не пройдёт мимо скоро, этот дом потеряет доступ к кабинету дантиста" }

    // physician overlay
    { key: "#physician_access_none", text: "Нет доступа к врачу." }
    { key: "#physician_access_low", text: "Мимо этого дома давно не проходил врач." }
    { key: "#physician_access_medium", text: "Мимо этого дома проходил врач." }
    { key: "#physician_access_high", text: "Мимо этого дома недавно проходил врач." }

    // education overlay
    { key: "#education_access_none", text: "У этого дома нет доступа ни к школам писцов, ни к библиотекам" }
    { key: "#education_access_school_or_library", text: "У этого дома есть доступ к школе писцов или к библиотеке" }
    { key: "#education_access_school_and_library", text: "У этого дома есть доступ и к школе писцов, и к библиотеке" }
    { key: "#education_access_academy_district", text: "У этого дома есть доступ к школе писцов и библиотеке. Его дети также находятся в районе академии" }

    // religion overlay
    { key: "#religion_access_none", text: "У этого дома нет доступа ни к каким храмам или святилищам" }
    { key: "#religion_access_one", text: "У этого дома есть доступ к храму только одного бога" }
    { key: "#religion_access_two", text: "У этого дома есть доступ к храмам 2 разных богов" }
    { key: "#religion_access_three", text: "У этого дома есть доступ к храмам 3 разных богов" }
    { key: "#religion_access_four", text: "У этого дома есть доступ к храмам 4 разных богов" }
    { key: "#religion_access_all", text: "У этого дома есть доступ к храмам всех богов" }
    { key: "#religion_access_shrine_and_all", text: "У этого дома есть доступ к святилищу и храмам всех богов" }

    // scribal school overlay
    { key: "#school_access_none", text: "У этого дома нет доступа к школе писцов" }
    { key: "#school_access_high", text: "Мимо этого дома недавно проходил учёный. У него будет доступ к школе писцов надолго" }
    { key: "#school_access_medium", text: "У этого дома есть доступ к школе писцов" }
    { key: "#school_access_low", text: "Если учёный не пройдёт мимо скоро, этот дом потеряет доступ к школе писцов" }

    // library overlay
    { key: "#library_access_none", text: "У этого дома нет доступа к библиотеке" }
    { key: "#library_access_high", text: "Мимо этого дома недавно проходил библиотекарь. У него будет доступ к библиотеке надолго" }
    { key: "#library_access_medium", text: "У этого дома есть доступ к библиотеке" }
    { key: "#library_access_low", text: "Если библиотекарь не пройдёт мимо него скоро, этот дом потеряет доступ к библиотеке" }
    { key: "#library_read_about_festivals", text: "Я читал о праздниках в далёких городах. Нам бы тоже не помешал один." }
    { key: "#library_people_are_sick", text: "Люди болеют. Даже медицинские папирусы выглядят обеспокоенными." }
    { key: "#library_no_food_in_city", text: "Трудно сосредоточиться на свитках, когда город голодает." }
    { key: "#library_defenses_are_weak", text: "Оборона тонка, как папирус. Один набег — и библиотека сгорит." }
    { key: "#library_need_more_workers", text: "Без работников даже полки останутся непрочитанными." }
    { key: "#library_gods_are_angry", text: "Тексты предупреждают о гневе богов. Стоит прислушаться." }
    { key: "#library_reputation_is_low", text: "Город с плохой репутацией редко надолго сохраняет библиотеки." }
    { key: "#library_high_unemployment", text: "Столько праздных рук. Хотя бы время есть взять свиток." }
    { key: "#library_low_entertainment", text: "Глазам нужен отдых от иероглифов. Хочу на представление!" }
    { key: "#library_city_is_ok", text: "Город неплох — сравним с другими, что я каталогизировал." }
    { key: "#library_city_is_amazing", text: "Этот город достоин лучших хроник!" }
    { key: "#library_info", group:87, id:1 }
    { key: "#library_info_idle", group:87, id:2 }
    { key: "#library_info_ok", group:87, id:3 }
    { key: "#sheets_of_papyrus", group:23, id:77 }

    // academy overlay
    { key: "#academy_access_none", text: "У этого дома нет доступа к академии" }
    { key: "#academy_access_high", text: "Мимо этого дома недавно проходил учитель. У него будет доступ к академии надолго" }
    { key: "#academy_access_medium", text: "У этого дома есть доступ к академии" }
    { key: "#academy_access_low", text: "Если учитель не пройдёт мимо него скоро, этот дом потеряет доступ к академии" }

    { key: "#top_menu_file", text: "Файл" }
    { key: "#top_menu_file_tooltip", text: "Загрузить, сохранить, начать новую игру и выйти" }
    { key: "#top_menu_options", text: "Параметры" }
    { key: "#top_menu_options_tooltip", text: "Настройки экрана, звука, скорости и сложности" }
    { key: "#autosave_slots", text: "Слоты автосохранения" }
    { key: "#top_menu_help", text: "Помощь" }
    { key: "#top_menu_help_tooltip", text: "Справка, подсказки и сведения об игре" }
    { key: "#top_menu_overseers", text: "Советники" }
    { key: "#top_menu_overseers_tooltip", text: "Обратиться к советникам о состоянии города" }
    { key: "#top_menu_funds", text: "Дб" }
    { key: "#top_menu_population", text: "Нас" }
    { key: "#top_menu_new_game", text: "Новая игра" }
    { key: "#top_menu_load_game", text: "Загрузить игру" }
    { key: "#top_menu_save_game", text: "Сохранить игру" }
    { key: "#top_menu_exit_game", text: "Выйти из игры" }
    { key: "#top_menu_delete_game", text: "Удалить игру" }
    { key: "#top_menu_display_settings", text: "Настройки дисплея" }
    { key: "#top_menu_sound_settings", text: "Настройки звука" }
    { key: "#top_menu_speed_settings", text: "Настройки скорости" }
    { key: "#top_menu_pyramid_speedup_off", text: "Ускорение пирамид - ВЫКЛ" }
    { key: "#top_menu_pyramid_speedup_on", text: "Ускорение пирамид - ВКЛ" }
    { key: "#top_menu_difficulty", text: "Сложность" }
    { key: "#top_menu_cities_egyptian", text: "Города - Египетские" }
    { key: "#top_menu_cities_classical", text: "Города - Классические" }
    { key: "#top_menu_popup_messages", text: "Всплывающие сообщения" }
    { key: "#top_menu_help_item", text: "Справка" }
    { key: "#top_menu_mouse_help_off", text: "Помощь мыши - ВЫКЛ" }
    { key: "#top_menu_mouse_help_some", text: "Помощь мыши - ЧАСТИЧНО" }
    { key: "#top_menu_mouse_help_full", text: "Помощь мыши - ПОЛНАЯ" }
    { key: "#top_menu_warnings_off", text: "Предупреждения - ВЫКЛ" }
    { key: "#top_menu_warnings_on", text: "Предупреждения - ВКЛ" }
    { key: "#top_menu_about", text: "О программе" }
    { key: "#top_menu_advisor_labor", text: "Надзиратель работников" }
    { key: "#top_menu_advisor_military", text: "Надзиратель армии" }
    { key: "#top_menu_advisor_imperial", text: "Политический надзиратель" }
    { key: "#top_menu_advisor_ratings", text: "Надзиратель рейтингов" }
    { key: "#top_menu_advisor_trade", text: "Надзиратель торговли" }
    { key: "#top_menu_advisor_population", text: "Надзиратель зернохранилищ" }
    { key: "#top_menu_advisor_health", text: "Надзиратель общественного здравоохранения" }
    { key: "#top_menu_advisor_education", text: "Надзиратель образования" }
    { key: "#top_menu_advisor_entertainment", text: "Надзиратель развлечений" }
    { key: "#top_menu_advisor_religion", text: "Надзиратель храмов" }
    { key: "#top_menu_advisor_financial", text: "Надзиратель казначейства" }
    { key: "#top_menu_advisor_chief", text: "Главный надзиратель" }
    { key: "#monthly_autosave_on", text: "Ежемесячное автосохранение ВКЛ" }
    { key: "#monthly_autosave_off", text: "Ежемесячное автосохранение ВЫКЛ" }
    { key: "#top_menu_funds_tooltip", text: "Текущие средства города" }
    { key: "#top_menu_population_tooltip", text: "Текущее население города" }
    { key: "#top_menu_date_tooltip", text: "Текущая дата!" }
    { key: "#month_jan", text: "Янв" }
    { key: "#month_feb", text: "Фев" }
    { key: "#month_mar", text: "Мар" }
    { key: "#month_apr", text: "Апр" }
    { key: "#month_may", text: "Май" }
    { key: "#month_jun", text: "Июн" }
    { key: "#month_jul", text: "Июл" }
    { key: "#month_aug", text: "Авг" }
    { key: "#month_sep", text: "Сен" }
    { key: "#month_oct", text: "Окт" }
    { key: "#month_nov", text: "Ноя" }
    { key: "#month_dec", text: "Дек" }
    { key: "#AD", text: "н.э." }
    { key: "#BC", text: "до н.э." }
    { key: "#top_menu_debug", text: "Отладка" }
    { key: "#top_menu_debug_render", text: "Рендер" }
    { key: "#top_menu_cheat_console", text: "Консоль читов" }
    { key: "#top_menu_properties_on", text: "Свойства ВКЛ" }
    { key: "#top_menu_properties_off", text: "Свойства ВЫКЛ" }
    { key: "#top_menu_terrain_paint_on", text: "Рисование местности ВКЛ" }
    { key: "#top_menu_terrain_paint_off", text: "Рисование местности ВЫКЛ" }
    { key: "#top_menu_write_video_on", text: "Запись видео ВКЛ" }
    { key: "#top_menu_write_video_off", text: "Запись видео ВЫКЛ" }
    { key: "#top_menu_buildings_on", text: "Здания ВКЛ" }
    { key: "#top_menu_buildings_off", text: "Здания ВЫКЛ" }
    { key: "#top_menu_js_debugger_on", text: "JS-отладчик ВКЛ" }
    { key: "#top_menu_js_debugger_off", text: "JS-отладчик ВЫКЛ" }
    { key: "#top_menu_editor_new_map", text: "Новая карта" }
    { key: "#top_menu_editor_load_map", text: "Загрузить карту" }
    { key: "#top_menu_editor_save_map", text: "Сохранить карту" }
    { key: "#top_menu_editor_exit", text: "Выйти из редактора" }
    { key: "#top_menu_editor_resets", text: "Сброс" }
    { key: "#top_menu_editor_clear_herds", text: "Очистить точки убийц" }
    { key: "#top_menu_editor_clear_fish", text: "Очистить рыбу" }
    { key: "#top_menu_editor_clear_invasions", text: "Очистить вторжения" }
    { key: "#top_menu_editor_empire", text: "Королевство" }
    { key: "#top_menu_editor_empire_choose", text: "Редактировать королевство" }

    { key: "#sidebar_speed_header", text: "Скорость" }

    { key: "#cannot_evolve_cause_low_desirability", text: "Это жилище не может эволюционировать, пока желательность района не улучшится." }
    { key: "#cannot_evolve_most_primitive_water_source", text: "Этот дом не может эволюционировать, так как у него нет доступа даже к самому примитивному источнику воды." }
    { key: "#cannot_evolve_access_to_water_carrier", text: "Этот дом не может эволюционировать, так как у него нет доступа к услугам водоноса." }
    { key: "#cannot_evolve_no_entertainment", text: "Этот дом не может эволюционировать, так как в этой местности нет развлечений." }
    { key: "#cannot_evolve_hardly_any_entertainment", text: "Этот дом не может эволюционировать, так как в этой местности едва ли есть какие-либо развлечения." }
    { key: "#cannot_evolve_too_little_entertainment", text: "Этот дом не может эволюционировать, так как в этой местности слишком мало развлечений." }
    { key: "#cannot_evolve_some_entertainment", text: "Этот дом не может эволюционировать, так как в этой местности есть некоторые развлечения, но недостаточно." }
    { key: "#cannot_evolve_good_entertainment", text: "Этот дом не может эволюционировать, так как в этой местности есть хорошие развлечения, но недостаточно разнообразия." }
    { key: "#cannot_evolve_excellent_entertainment", text: "Этот дом не может эволюционировать, так как в этой местности есть превосходные развлечения, но заведения слишком переполнены или им не хватает разнообразия для взыскательных писцовых классов." }
    { key: "#cannot_evolve_needs_supply_food", text: "Этот дом не может эволюционировать, так как ему нужна поставка еды от местного базара." }
    { key: "#cannot_evolve_needs_second_type_food", text: "Этот дом не может эволюционировать, так как ему нужен второй тип еды, поставляемый от местного базара, чтобы побудить более богатых египтян въехать." }
    { key: "#cannot_evolve_needs_third_type_food", text: "Этот дом не может эволюционировать, так как ему нужен третий тип еды, поставляемый от местного базара, чтобы побудить более высокий класс египтян въехать." }
    { key: "#cannot_evolve_needs_access_bazaar", text: "Этот дом не может эволюционировать, так как у него нет доступа к местному базару." }
    { key: "#cannot_evolve_needs_low_access_bazaar", text: "Этот дом не может эволюционировать. Хотя у него есть доступ к местному базару, сам базар с трудом получает запасы еды." }
    { key: "#cannot_evolve_needs_basic_education", text: "Этот дом не может эволюционировать, так как у него нет базовых образовательных учреждений, предоставляемых либо школой писцов, либо библиотекой." }
    { key: "#cannot_evolve_needs_library_education", text: "Этот дом не может эволюционировать, так как его доступ к образованию должен быть улучшен доступом к библиотеке." }
    { key: "#cannot_evolve_needs_school_education", text: "Этот дом не может эволюционировать, так как его доступ к образованию должен быть улучшен доступом к школе писцов." }
    { key: "#cannot_evolve_needs_academy_education", text: "неиспользуемая строка, сообщающая об эволюции, остановленной из-за отсутствия доступа к академии." }
    { key: "#cannot_evolve_needs_magistrate", text: "Этот дом не может эволюционировать, так как у него нет доступа к местному магистрату из здания суда." }
    { key: "#cannot_evolve_needs_pottery", text: "Этот дом не может эволюционировать. Ему нужны поставки керамики, предоставленные ему его местным базаром, прежде чем более богатый класс граждан въедет." }
    { key: "#cannot_evolve_needs_religious", text: "Этот дом не может эволюционировать, так как у него нет доступа ни к каким местным религиозным учреждениям." }
    { key: "#cannot_evolve_needs_religious_two_gods", text: "У этого дома есть доступ к храмам только одного бога. Он не улучшится, пока жители не смогут воздать почести другим богам." }
    { key: "#cannot_evolve_needs_religious_three_gods", text: "У этого дома есть доступ к храмам только двух богов. Он не улучшится, пока жители не смогут воздать почести другим богам." }
    { key: "#cannot_evolve_needs_dentist", text: "Этот дом не может эволюционировать, так как у него нет местного доступа к дантисту." }
    { key: "#cannot_evolve_needs_physician", text: "Этот дом не может эволюционировать, так как у него фактически нет медицинского обеспечения. У него нет доступа ни к врачу, ни к моргу." }
    { key: "#cannot_evolve_needs_mortuary_has_physician", text: "Этот дом не может эволюционировать, так как он хочет большего медицинского обеспечения. Покрытие врачами хорошее, но нет местного доступа к моргу." }
    { key: "#cannot_evolve_needs_physician_mortuary_has", text: "Этот дом не может эволюционировать, так как он хочет большего медицинского обеспечения. Есть местный доступ к моргу, но нужен доступ к врачу." }
    { key: "#cannot_evolve_needs_linen", text: "Этот дом не может эволюционировать. Ему нужны поставки полотна, предоставленные ему его местным базаром, прежде чем более богатый класс граждан въедет." }
    { key: "#cannot_evolve_needs_beer", text: "Этот дом не может эволюционировать. Ему нужны поставки пива, предоставленные ему его местным базаром, прежде чем более богатый класс граждан въедет." }
    { key: "#cannot_evolve_needs_jewlery", text: "Этот дом не может эволюционировать. Прежде чем более богатый класс граждан въедет, местный базар должен поставлять этому жилищу предметы роскоши, такие как" }
    { key: "#cannot_evolve_needs_second_luxury", text: "Чтобы дом развился, базар должен поставлять ему второй вид предметов роскоши, такой как" }
    { key: "#run_out_of_jewelry", text: "Этот дом скоро деградирует. Живущим здесь праздным писцам нужен базар, который поставляет предметы роскоши, такие как" }
    { key: "#run_out_of_second_luxury", text: "Этот дом скоро деградирует: его взыскательным жильцам нужен второй вид предметов роскоши, такой как" }

    { key: "#house_low_desirabilty", text: "Этот дом скоро деградирует. Падающая желательность жизни в этой местности тянет его вниз" }
    { key: "#not_visited_by_water_carrier", text: "Этот дом скоро деградирует, так как его не посещает водонос" }
    { key: "#no_entertainment_to_be_found", text: "Этот дом скоро деградирует, так как в этой местности нет развлечений" }
    { key: "#any_entertainment_in_location", text: "Этот дом скоро деградирует, так как в этой местности едва ли есть какие-либо развлечения" }
    { key: "#too_little_entertainment_in_location", text: "Этот дом скоро деградирует, так как в этой местности слишком мало развлечений" }
    { key: "#some_entertainment_found_location", text: "Этот дом скоро деградирует. В этой местности есть некоторые развлечения, но недостаточно" }
    { key: "#good_entertainment_found_location", text: "Этот дом скоро деградирует. В этой местности есть хорошие развлечения, но недостаточно разнообразия" }
    { key: "#excellent_entertainment_found_location", text: "Этот дом скоро деградирует. В этой местности есть превосходные развлечения, но заведения слишком переполнены или им не хватает разнообразия для взыскательных писцовых классов" }
    { key: "#one_food_type_need", text: "Этот дом скоро деградирует, так как он не получал никаких поставок еды недавно от местного базара" }
    { key: "#two_food_types_need", text: "Этот дом скоро деградирует, так как в настоящее время он имеет доступ только к одному типу еды от своего местного базара. Это отпугивает более богатых граждан." }
    { key: "#three_food_types_need", text: "Этот дом скоро деградирует, так как в настоящее время он получает только два типа еды от своего местного базара. Это отпугивает писцовые классы." }
    { key: "#no_bazaar_access", text: "Этот дом скоро деградирует. Он потерял доступ к базару." }
    { key: "#no_access_to_magistrates", text: "Этот дом скоро деградирует, так как у него нет доступа к магистратам из зданий суда." }
    { key: "#run_out_of_pottery", text: "Этот дом скоро деградирует. У него закончилась керамика, и его местный базар в лучшем случае имеет нерегулярные поставки." }
    { key: "#lost_all_access_to_local_religious", text: "Этот дом скоро деградирует, так как он потерял весь доступ к местным религиозным учреждениям." }
    { key: "#access_to_one_local_religious", text: "Этот дом скоро деградирует. Его доступ к местным религиозным учреждениям был сокращён до храма только одного бога." }
    { key: "#access_to_two_local_religious", text: "Этот дом скоро деградирует. Его ранее превосходные религиозные учреждения были сокращены до храмов только двух богов." }
    { key: "#lost_dentist_access", text: "Этот дом скоро деградирует, так как он потерял доступ к дантисту." }
    { key: "#no_access_to_physician", text: "Этот дом скоро деградирует, так как теперь у него горестное медицинское обеспечение. Мало того, что ему не хватает доступа к морщинику, но доступ к врачу также менее чем идеальный." }
    { key: "#no_access_to_mortuary", text: "Этот дом скоро деградирует, так как его медицинское обеспечение было урезано. Покрытие врачами хорошее, но нет местного доступа к моргу." }
    { key: "#hard_access_to_physician", text: "Этот дом скоро деградирует, так как его медицинское обеспечение было урезано. Есть местный доступ к моргу, но кабинет врача трудно найти." }
    { key: "#run_out_of_linen", text: "Этот дом скоро деградирует, так как у него закончилось полотно и его местный базар в лучшем случае имеет нерегулярные поставки." }
    { key: "#run_out_of_beer", text: "Этот дом скоро деградирует, так как у него закончилось пиво и его местный базар в лучшем случае имеет нерегулярные поставки." }
    { key: "#mansion_protected_by_police", text: "Защищено полицией" }
    { key: "#mansion_not_protected_theft", text: "Нет защиты — воры могут украсть сбережения" }

    { key: "#overlay_menu_normal", text: "Обычный" }
    { key: "#overlay_menu_risks", text: "Риски" }
    { key: "#overlay_menu_water", text: "Вода" }
    { key: "#overlay_menu_entertainment", text: "Развлечения" }
    { key: "#overlay_menu_religion", text: "Религия" }
    { key: "#overlay_menu_education", text: "Образование" }
    { key: "#overlay_menu_health", text: "Здоровье" }
    { key: "#overlay_menu_administration", text: "Администрация" }
    { key: "#overlay_menu_food", text: "Еда" }
    { key: "#overlay_menu_other", text: "Прочее" }

    { key: "#overlay_fire", text: "Пожар" }
    { key: "#overlay_damage", text: "Повреждения" }
    { key: "#overlay_architect_reach", text: "Досягаемость архитектора" }
    { key: "#overlay_architect_reach_hint", text: "Кликните по посту архитектора" }
    { key: "#overlay_architect_reach_tile", text: "В зоне патруля архитектора" }
    { key: "#overlay_crime", text: "Преступность" }
    { key: "#overlay_entertainment", text: "Развлечения" }
    { key: "#overlay_booth", text: "Жонглёр" }
    { key: "#overlay_bandstand", text: "Музыкант" }
    { key: "#overlay_pavilion", text: "Танцор" }
    { key: "#overlay_senet_house", text: "Игроки в сенет" }
    { key: "#overlay_zoo", text: "Зоопарк" }
    { key: "#overlay_education", text: "Образование" }
    { key: "#overlay_scribal_school", text: "Школы писцов" }
    { key: "#overlay_library", text: "Библиотека" }
    { key: "#overlay_academy", text: "Академия" }
    { key: "#overlay_apothecary", text: "Аптекарь" }
    { key: "#overlay_dentist", text: "Дантист" }
    { key: "#overlay_physician", text: "Врач" }
    { key: "#overlay_mortuary", text: "Морг" }
    { key: "#overlay_tax_income", text: "Налоговый доход" }
    { key: "#overlay_bazaar_access", text: "Доступ к базару" }
    { key: "#overlay_desirability", text: "Привлекательность" }
    { key: "#overlay_fertility", text: "Плодородие" }
    { key: "#overlay_magistrate", text: "Судья" }
    { key: "#overlay_food_stocks", text: "Запасы еды" }
    { key: "#overlay_labor", text: "Труд" }
    { key: "#overlay_labor_access", text: "Доступ к рабочей силе" }
    { key: "#overlay_native", text: "Местный" }
    { key: "#overlay_problems", text: "Проблемы" }
    { key: "#overlay_routing", text: "Маршруты" }
    { key: "#overlay_malaria_risk", text: "Риск малярии" }
    { key: "#overlay_health", text: "Здоровье" }
    { key: "#overlay_criminal", text: "Преступник" }
    { key: "#overlay_osiris", text: "Осирис" }
    { key: "#overlay_ra", text: "Ра" }
    { key: "#overlay_ptah", text: "Птах" }
    { key: "#overlay_seth", text: "Сет" }
    { key: "#overlay_bast", text: "Баст" }
    { key: "#TR_PALACE_TOOLTIP_UNEMPLOYMENT", text: "Безработица" }
    { key: "#TR_PALACE_TOOLTIP_CULTURE_RATING", text: "Рейтинг культуры" }
    { key: "#TR_PALACE_TOOLTIP_PROSPERITY_RATING", text: "Рейтинг процветания" }
    { key: "#TR_PALACE_TOOLTIP_MONUMENT_RATING", text: "Рейтинг монумента" }
    { key: "#TR_PALACE_TOOLTIP_KINGDOM_RATING", text: "Рейтинг королевства" }
    { key: "#crete", text: "КРИТ" }
    { key: "#cyprus", text: "КИПР" }
    { key: "#eastern_africa", text: "ВОСТОЧНАЯ АФРИКА" }
    { key: "#eastern_desert", text: "ВОСТОЧНАЯ ПУСТЫНЯ" }
    { key: "#greece", text: "ГРЕЦИЯ" }
    { key: "#libya", text: "ЛИВИЯ" }
    { key: "#lower_egypt", text: "НИЖНИЙ ЕГИПЕТ" }
    { key: "#delta", text: "ДЕЛЬТА" }
    { key: "#fayuum", text: "ФАЙЮМ" }
    { key: "#nubia", text: "НУБИЯ" }
    { key: "#palestine", text: "ПАЛЕСТИНА" }
    { key: "#sinai", text: "СИНАЙ" }
    { key: "#syria", text: "СИРИЯ" }
    { key: "#upper_egypt", text: "ВЕРХНИЙ ЕГИПЕТ" }
    { key: "#western_desert", text: "ЗАПАДНАЯ ПУСТЫНЯ" }
    { key: "#lebanon", text: "ЛИВАН" }
    { key: "#canaan", text: "ХАНААН" }
    { key: "#need_220_blocks_of_sandstone_for_sun_temple", group:19, id:88 }
    { key: "#only_one_sun_temple_at_a_time", group:19, id:89 }
    { key: "#causeway_needs_water", group:19, id:212 }
    { key: "#one_caesareum_only", group:19, id:243 }
    { key: "#abu_simbel_not_demolishable", text: "Абу-Симбел нельзя снести" }
    { key:"#must_build_on_explored_land", text:"Строить можно только на разведанной земле" }
    { key:"#TR_CONFIG_FOG_OF_WAR", text:"Enhanced: туман войны (неразведанная земля чёрная, вне обзора — затемнена)" }
    { key:"#ai_governor_tooltip", text:"Настройки AI-губернатора: расчищает руины, ставит пожарных и архитекторов, обслуживает дома, достраивает жильё, защищает город, держит казну и ведёт торговлю" }
    { key:"#ai_governor_title", text:"AI-губернатор" }
    { key:"#ai_governor_active", text:"Губернатор включён" }
    { key:"#ai_governor_clear_ruins", text:"Расчищать руины" }
    { key:"#ai_governor_cover_fire", text:"Пожарные у опасных зданий" }
    { key:"#ai_governor_cover_collapse", text:"Архитекторы у ветхих зданий" }
    { key:"#ai_governor_build_housing", text:"Достраивать жильё" }
    { key:"#ai_governor_serve_water", text:"Вода для домов" }
    { key:"#ai_governor_serve_food", text:"Базары, амбар, фермы" }
    { key:"#ai_governor_serve_religion", text:"Храмы для домов" }
    { key:"#ai_governor_serve_health", text:"Врачи и дантисты" }
    { key:"#ai_governor_serve_entertainment", text:"Развлечения для домов" }
    { key:"#ai_governor_collect_taxes", text:"Сборщики налогов" }
    { key:"#ai_governor_defend_city", text:"Отправлять роты на врага" }
    { key:"#ai_governor_hold_funds", text:"Налоги и жалованье под казну" }
    { key:"#ai_governor_manage_trade", text:"Импорт и экспорт" }
    { key:"#ai_governor_open_routes", text:"Открывать нужные пути" }
    { key:"#ai_governor_target_population", text:"Целевое население" }
    { key:"#ai_governor_min_funds", text:"Не тратить ниже" }
    { key:"#ai_governor_target_funds", text:"Держать в казне" }
]
