log_info("akhenaten: eventmsg polish started")

eventmsg_po = [
  { key:PHRASE_egyptian_city_attacked_title_P, text: "Miasto egipskie atakowane" }
  { key:PHRASE_egyptian_city_attacked_title_C, text: "Miasto egipskie atakowane" }
  { key:PHRASE_egyptian_city_attacked_initial_announcement_P, text: 	"[greeting] [player_name],[reason_phrase] niewierni atakują. Wszechmocny Faraon rozkazuje ci wysłać oddziały wojskowe do [city_name] by zwalczyć wroga. Powinieneś wyekspediować wojsko tak szybko, jak to możliwe." }
  { key:PHRASE_egyptian_city_attacked_initial_announcement_C, text: 	"[greeting] [player_name], [reason_phrase] [city_name], miasto egipskie, jest atakowane i potrzebuje twojej pomocy. Powinieneś wyekspediować wojsko w ciągu [travel_time] miesięcy." }
  { key:PHRASE_egyptian_city_attacked_first_reminder_P, text: 	"[greeting] [player_name], armie boskiego Faraona wciąż walczą z agresorami w [city_name]. Wyekspediuj posiłki w ciągu następnych sześciu miesięcy lub licz się ze ściągnięciem na siebie gniewu Faraona." }
  { key:PHRASE_egyptian_city_attacked_first_reminder_C, text: 	"[greeting] [player_name], zapomniałeś o [city_name]? Wyślij oddziały wojskowe w ciągu następnych sześciu miesięcy, albo konsekwencje mogą być okropne." }
  { key:PHRASE_egyptian_city_attacked_last_reminder_P, text: 	"[greeting] [player_name], Faraon niecierpliwi się czekając na twe wojsko. Wyślij oddziały do [city_name], zanim będzie za późno!" }
  { key:PHRASE_egyptian_city_attacked_last_reminder_C, text: 	"[greeting] [player_name], [city_name] może wkrótce przegrać ze swymi wrogami. Szybko wyślij wojsko do [city_name], które jest w potrzebie." }
  { key:PHRASE_egyptian_city_attacked_comply_reason_P_A, text: "ponieważ twoje oddziały wojskowe pokonały wrogów Faraona w [city_name]," }
  { key:PHRASE_egyptian_city_attacked_comply_reason_P_B, text: "oddziały pokonały wrogów Faraona w [city_name]. Natomiast" }
  { key:PHRASE_egyptian_city_attacked_comply_reason_P_C, text: "chociaż twoje oddziały pokonały wrogów Faraona w [city_name]," }
  { key:PHRASE_egyptian_city_attacked_comply_reason_C_A, text: "ponieważ twoje oddziały umiejętnie pokonały wroga w [city_name]," }
  { key:PHRASE_egyptian_city_attacked_comply_reason_C_B, text: "twoje oddziały wojskowe umiejętnie pokonały wroga w [city_name]. Natomiast" }
  { key:PHRASE_egyptian_city_attacked_comply_reason_C_C, text: "chociaż twoje oddziały wojskowe umiejętnie pokonały wroga w [city_name]," }
  { key:PHRASE_egyptian_city_attacked_too_late_reason_P_A, text: "ponieważ zwlekałeś z wysłaniem wojska, które miało pomóc armii Faraona w zwalczeniu wroga w [city_name]," }
  { key:PHRASE_egyptian_city_attacked_too_late_reason_P_B, text: "armia Faraona przegrała bitwę pod [city_name], ponieważ twoje wojsko przybyło zbyt późno. To stało się pretekstem, by" }
  { key:PHRASE_egyptian_city_attacked_too_late_reason_P_C, text: "twoje oddziały przybyły zbyt późno by pomóc armii Faraona zwalczyć wroga w [city_name], ale twoje wysiłki nie pozostały niedocenione. W wyniku tego," }
  { key:PHRASE_egyptian_city_attacked_too_late_reason_C_A, text: "ponieważ zbyt długo czekałeś z wysłaniem swych oddziałów wojskowych do obrony [city_name]," }
  { key:PHRASE_egyptian_city_attacked_too_late_reason_C_B, text: "twoje wojsko nie przybyło na czas by pomóc w obronie [city_name]. To stało się pretekstem, by" }
  { key:PHRASE_egyptian_city_attacked_too_late_reason_C_C, text: "twoje oddziały wojskowe przybyły zbyt późno, by pomóc [city_name], ale skoro postarałeś się i miałeś zamiar poświęcić swych własnych żołnierzy," }
  { key:PHRASE_egyptian_city_attacked_refuse_reason_P_A, text: "ponieważ odmówiłeś Faraonowi oddziałów wojskowych, których potrzebował by walczyć z wrogiem pod [city_name]," }
  { key:PHRASE_egyptian_city_attacked_refuse_reason_P_B, text: "Faraon dowiedział się, że odmówiłeś wysłania oddziałów wojskowych, których potrzebował by walczyć z wrogiem pod [city_name]. Natomiast" }
  { key:PHRASE_egyptian_city_attacked_refuse_reason_P_C, text: "chociaż odmówiłeś Faraonowi oddziałów, których potrzebował, by walczyć z wrogiem pod [city_name]," }
  { key:PHRASE_egyptian_city_attacked_refuse_reason_C_A, text: "ponieważ odmówiłeś wysłania wymaganych oddziałów do pokonania najeźdźców w [city_name]," }
  { key:PHRASE_egyptian_city_attacked_refuse_reason_C_B, text: 	"[city_name] rozpacza, że odmówiłeś wysłania wymaganych oddziałów wojskowych do pokonania wroga. Również" }
  { key:PHRASE_egyptian_city_attacked_refuse_reason_C_C, text: "chociaż odmówiłeś wysłania wymaganych oddziałów do pokonania najeźdźców w [city_name]," }
  { key:PHRASE_egyptian_city_attacked_lost_battle_reason_P_A, text: "ponieważ oddziały, które wysłałeś Faraonowi do [city_name] były zbyt słabe by pokonać wroga," }
  { key:PHRASE_egyptian_city_attacked_lost_battle_reason_P_B, text: "nieliczne oddziały, które wysłałeś by pomóc Faraonowi zostały pokonane pod [city_name]." }
  { key:PHRASE_egyptian_city_attacked_lost_battle_reason_P_C, text: "mimo faktu, iż twoje oddziały były zbyt słabe by pomóc Faraonowi pod [city_name]," }
  { key:PHRASE_egyptian_city_attacked_lost_battle_reason_C_A, text: "ponieważ oddziały, które wysłałeś do [city_name] nie były dość mocne by pokonać atakujących," }
  { key:PHRASE_egyptian_city_attacked_lost_battle_reason_C_B, text: "twoje nieliczne siły zbrojne zostały pokonane pod [city_name]. To niezbyt chlubna wiadomość, a dzięki temu pojawił się pretekst, by" }
  { key:PHRASE_egyptian_city_attacked_lost_battle_reason_C_C, text: "chociaż twoje oddziały nie wygrały pod [city_name]," }
  { key:PHRASE_egyptian_city_attacked_no_reason_P_A, text: "pragnąca ekspansji" }
  { key:PHRASE_egyptian_city_attacked_no_reason_P_B, text: "twoje problemy jeszcze się nie skończyły, bowiem" }
  { key:PHRASE_egyptian_city_attacked_no_reason_P_C, text: 	"" }
  { key:PHRASE_egyptian_city_attacked_no_reason_C_A, text: "dawne waśnie rozgorzały na nowo i" }
  { key:PHRASE_egyptian_city_attacked_no_reason_C_B, text: "twoje problemy jeszcze się nie skończyły, bowiem" }
  { key:PHRASE_egyptian_city_attacked_no_reason_C_C, text: 	"" }

  { key: PHRASE_distant_battle_title_P, text: "Odległa bitwa" }
  { key: PHRASE_distant_battle_title_C, text: "Odległa bitwa" }
  { key: PHRASE_distant_battle_initial_announcement_P, text: "[greeting] [player_name], [reason_phrase] armia egipska jest zaangażowana w zaciekłą bitwę. Mocny Faraon żąda, byś wysłał oddziały wojskowe do odległego miasta [city_name]. Wyślij wojsko w ciągu [travel_time] miesięcy." }
  { key: PHRASE_distant_battle_initial_announcement_C, text: "[greeting] [player_name], [reason_phrase] armia egipska jest zaangażowana w walkę w odległym mieście [city_name]. Wyślij na pomoc wojsko w ciągu [travel_time] miesięcy." }
  { key: PHRASE_distant_battle_first_reminder_P, text: 	"[greeting] [player_name], krwawa bitwa pod [city_name] trwa, a Faraon nadal potrzebuje twoich żołnierzy. Wyślij ich w ciągu następnych sześciu miesięcy, jeśli mają przybyć na czas. Twoja odmowa może być kosztowna." }
  { key: PHRASE_distant_battle_first_reminder_C, text: 	"[greeting] [player_name], bitwa o [city_name] wre. Wyślij oddziały wojskowe w ciągu następnych sześciu miesięcy jeśli mają dotrzeć na czas. To może być twoja szansa na udział w chwalebnym zwycięstwie." }
  { key: PHRASE_distant_battle_last_reminder_P, text: 	"[greeting] [player_name], armia egipska nadal toczy bitwę o [city_name], a szlachetny Faraon żąda byś bardzo szybko przysłał posiłki. Nie gniewaj Faraona zwłaszcza teraz, kiedy jest w nastroju do walki." }
  { key: PHRASE_distant_battle_last_reminder_C, text: 	"[greeting] [player_name], bitwa o [city_name] trwa. Jeśli bardzo szybko wyślesz tam wojsko na pomoc, Egipt może jeszcze odnieść chwalebne zwycięstwo." }
  { key: PHRASE_distant_battle_comply_reason_P_A, text: "ponieważ zwycięstwo Faraona pod [city_name] zależało od twoich oddziałów," }
  { key: PHRASE_distant_battle_comply_reason_P_B, text: "twoje oddziały wojskowe pomogły Faraonowi odnieść zwycięstwo pod [city_name]. Ciekawe, czy ma to wpływ na dalsze wydarzenia:" }
  { key: PHRASE_distant_battle_comply_reason_P_C, text: "mimo że twoje oddziały wojskowe pomogły Faraonowi odnieść zwycięstwo pod [city_name]," }
  { key: PHRASE_distant_battle_comply_reason_C_A, text: "ponieważ twoje oddziały wojskowe pomogły odnieść zwycięstwo pod [city_name]," }
  { key: PHRASE_distant_battle_comply_reason_C_B, text: "mieszkańcy [city_name] są ci wdzięczni za wsparcie wojskowe, które okazało się być niezastąpione. Podczas gdy żołnierze szykują się na powrót do domu," }
  { key: PHRASE_distant_battle_comply_reason_C_C, text: "mimo że twoje oddziały wojskowe okazały się niezbędne do zwycięstwa pod [city_name]," }
  { key: PHRASE_distant_battle_too_late_reason_P_A, text: "ponieważ twoje oddziały wojskowe nie przybyły na czas, by pomóc Faraonowi pod [city_name]," }
  { key: PHRASE_distant_battle_too_late_reason_P_B, text: "twoje oddziały wojskowe nie przybyły na czas, by pomóc Faraonowi pod [city_name]. Zanim jednak wrócą do ciebie, wiedz, że" }
  { key: PHRASE_distant_battle_too_late_reason_P_C, text: "chociaż twoje oddziały wojskowe przybyły za późno by pomóc Faraonowi pod [city_name], twoja gotowość do poświęceń dla królestwa jest wielce doceniana, W rezultacie," }
  { key: PHRASE_distant_battle_too_late_reason_C_A, text: "ponieważ twoje oddziały przybyły za późno, by pomóc walczyć w bitwie pod [city_name]," }
  { key: PHRASE_distant_battle_too_late_reason_C_B, text: "twoje oddziały wojskowe przybyły za późno, by pomóc walczyć w bitwie pod [city_name]. Ponadto," }
  { key: PHRASE_distant_battle_too_late_reason_C_C, text: "chociaż twoje oddziały przybyły za późno, by pomóc walczyć w bitwie pod [city_name], twoja gotowość do poświęceń dla królestwa jest wielce doceniana, W rezultacie, " }
  { key: PHRASE_distant_battle_refuse_reason_P_A, text: "ponieważ ewidentnie odmówiłeś prośbie Faraona o wsparcie wojskowe przy bitwie pod [city_name]," }
  { key: PHRASE_distant_battle_refuse_reason_P_B, text: "ewidentnie odmówiłeś prośbie Faraona o wsparcie wojskowe przy bitwie pod [city_name]. To było nierozsądne, ale w każdym wypadku," }
  { key: PHRASE_distant_battle_refuse_reason_P_C, text: "chociaż odmówiłeś prośbie Faraona o wsparcie wojskowe przy bitwie pod [city_name]," }
  { key: PHRASE_distant_battle_refuse_reason_C_A, text: "ponieważ nie wysłałeś potrzebnych oddziałów wojskowych na bitwę pod [city_name]," }
  { key: PHRASE_distant_battle_refuse_reason_C_B, text: "nie udzieliłeś wsparcia wojskowego dla [city_name], co było dla miasta niepomyślne. Nawiasem mówiąc," }
  { key: PHRASE_distant_battle_refuse_reason_C_C, text: "chociaż odmówiłeś wysłania potrzebnych oddziałów na bitwę pod [city_name]," }
  { key: PHRASE_distant_battle_lost_battle_reason_P_A, text: "ponieważ oddziały wojskowe, które wysłałeś do [city_name] były zbyt słabe by pokonać przeciwnika Faraona," }
  { key: PHRASE_distant_battle_lost_battle_reason_P_B, text: "oddziały, które wysłałeś do [city_name] zostały pokonane przez wrogów Egiptu. Dodatkowo," }
  { key: PHRASE_distant_battle_lost_battle_reason_P_C, text: "chociaż oddziały wojskowe, które wysłałeś do [city_name] zostały pokonane przez wrogów Egiptu," }
  { key: PHRASE_distant_battle_lost_battle_reason_C_A, text: "ponieważ oddziałom wojskowym, które wysłałeś do [city_name] zabrakło siły i energii by zniszczyć wroga," }
  { key: PHRASE_distant_battle_lost_battle_reason_C_B, text: "oddziałom wojskowym, które wysłałeś do [city_name] zabrakło siły i energii by uśmiercić nieprzyjaciół. Bądź również świadomy, że " }
  { key: PHRASE_distant_battle_lost_battle_reason_C_C, text: "chociaż oddziały wojskowe, które wysłałeś do [city_name] nie były w stanie zniszczyć wroga," }
  { key: PHRASE_distant_battle_no_reason_P_A, text: "zważ na okrzyk wojenny, bowiem"			 }
  { key: PHRASE_distant_battle_no_reason_P_B, text: "nasze kłopoty wciąż trwają" }
  { key: PHRASE_distant_battle_no_reason_P_C, text: 	"" }
  { key: PHRASE_distant_battle_no_reason_C_A, text: "ostrzeż swych żołnierzy, bowiem" }
  { key: PHRASE_distant_battle_no_reason_C_B, text: "problem się nie skończył, bowiem" }
  { key: PHRASE_distant_battle_no_reason_C_C, text: 	"" }

  { key:PHRASE_general_request_title_P, text:"Faraon prosi o towary" }
  { key:PHRASE_general_request_title_C, text:"Miasto prosi o towary" }
  { key:PHRASE_general_request_initial_announcement_P,text:	"[greeting] [player_name], [reason_phrase] niezrównany Faraon żąda, byś wysłał [amount] [item] do [city_name] w ciągu [time_allotted] miesięcy. Zastosowanie się do prośby może przynieść szacunek Faraona." }
  { key:PHRASE_general_request_initial_announcement_C,text:	"[greeting] [player_name], [reason_phrase] miasto [city_name] prosi o wysłanie [amount] [item] w ciągu [time_allotted] miesięcy. Pomoc [city_name] może później przynieść korzyści." }
  { key:PHRASE_general_request_reminder_P, text:	"[greeting] [player_name], Faraon zastanawia się, dlaczego [city_name] nie otrzymało [amount] [item]. Pozostało ci 6 miesięcy by zastosować się do prośby Faraona." }
  { key:PHRASE_general_request_reminder_C, text:	"[greeting] [player_name], [city_name] z troską oczekuje przybycia [amount] [item]. Pozostało ci 6 miesięcy by się zastosować." }
  { key:PHRASE_general_request_overdue_P, text:	"[greeting] [player_name], chcesz sprowokować Faraona? Nie wysłałeś [amount] [item] do [city_name] na czas. Nawet spóźniona próba wypełnienia tej prośby może nieco uspokoić Faraona." }
  { key:PHRASE_general_request_overdue_C, text:	"[greeting] [player_name] twój czas się skończył, a nadal nie wysłałeś [amount] [item] do [city_name]. Nawet spóźniona próba wypełnienia tej prośby może nieco uspokoić mieszkańców [city_name]." }
  { key:PHRASE_general_request_warning_P, text:	"[greeting] [player_name], pozostało ci tylko sześć miesięcy by wypełnić prośbę Faraona i wysłać [amount] [item] do [city_name]. Nie pozwól, by uznano cię za osobę nieodpowiedzialną." }
  { key:PHRASE_general_request_warning_C, text:	"[greeting] [player_name], wyślij [city_name] [amount] [item] w ciągu sześciu miesięcy lub ryzykuj, że z sąsiadów zrobisz sobie wrogów. " }
  { key:PHRASE_general_request_comply_reason_P_A, text:"ponieważ spełniłeś prośbę Faraona i wysłałeś [amount] [item] do [city_name]," }
  { key:PHRASE_general_request_comply_reason_P_B, text:"spełniłeś prośbę Faraona o wysłanie [amount] [item] do [city_name]. Przy okazji," }
  { key:PHRASE_general_request_comply_reason_P_C, text:"spełniłeś prośbę Faraona o wysłanie [amount] [item] do [city_name], jednakże," }
  { key:PHRASE_general_request_comply_reason_C_A, text:"ponieważ wysłałeś [amount] [item] do [city_name] jak proszono," }
  { key:PHRASE_general_request_comply_reason_C_B, text:	"[city_name] otrzymało [amount] [item]. Powinieneś również wiedzieć, że " }
  { key:PHRASE_general_request_comply_reason_C_C, text:"mimo że wysłałeś [amount] [item] do [city_name] jak proszono," }
  { key:PHRASE_general_request_too_late_reason_P_A, text:"ponieważ zwlekałeś z wypełnieniem prośby Faraona o [amount] [item]," }
  { key:PHRASE_general_request_too_late_reason_P_B, text:"prośba Faraona o [amount] [item] nie została należycie wypełniona, ponieważ się spóźniłeś. Dodatkowo," }
  { key:PHRASE_general_request_too_late_reason_P_C, text:"zwlekałeś z wypełnieniem prośby Faraona o [amount] [item], ale mimo wszystko twoje wysiłki zostały docenione. W rezultacie," }
  { key:PHRASE_general_request_too_late_reason_C_A, text:"ponieważ spóźniłeś się z wypełnieniem prośby [city_name] o [amount] [item]," }
  { key:PHRASE_general_request_too_late_reason_C_B, text:"spóźniłeś się z wysłaniem [amount] [item] do [city_name]. Powinieneś być świadomy, że " }
  { key:PHRASE_general_request_too_late_reason_C_C, text:"mimo że spóźniłeś się z wysłaniem [amount] [item] do [city_name], twoje wysiłki zostały docenione. W rezultacie," }
  { key:PHRASE_general_request_refuse_reason_P_A, text:"ponieważ zignorowałeś prośbę Faraona o [amount] [item]," }
  { key:PHRASE_general_request_refuse_reason_P_B, text:"zignorowałeś prośbę Faraona o [amount] [item], z czego na pewno nie będzie on zadowolony. Dodatkowo," }
  { key:PHRASE_general_request_refuse_reason_P_C, text:"mimo że zignorowałeś prośbę Faraona o [amount] [item]," }
  { key:PHRASE_general_request_refuse_reason_C_A, text:"ponieważ nie wysłałeś [amount] [item] do [city_name]," }
  { key:PHRASE_general_request_refuse_reason_C_B, text:"nie zdołałeś wysłać [amount] [item] do [city_name] i mieszkańcy nie są ci za to wdzięczni. Tymczasem," }
  { key:PHRASE_general_request_refuse_reason_C_C, text:"pomimo faktu, że nie zdołałeś wysłać [amount] [item] do [city_name]," }
  { key:PHRASE_general_request_no_reason_P_A, text:"Faraon pragnie powiększyć swój majątek, dlatego" 			 }
  { key:PHRASE_general_request_no_reason_P_B, text:"chciwość Faraona wydaje się nie mieć końca, bowiem" }
  { key:PHRASE_general_request_no_reason_P_C, text:	"" }
  { key:PHRASE_general_request_no_reason_C_A, text:"potrzeby mieszkańców Egiptu są coraz większe, dlatego" }
  { key:PHRASE_general_request_no_reason_C_B, text:"to wydaje się nie mieć końca, bowiem" }
  { key:PHRASE_general_request_no_reason_C_C, text:	"" }

  { key: PHRASE_great_festival_title_P, text: "Wielkie święto na cześć bóstwa [god]" }
  { key: PHRASE_great_festival_title_C, text: "Lokalne święto na cześć bóstwa [god]" }
  { key: PHRASE_great_festival_initial_announcement_P, text:	"[greeting] [player_name], [reason_phrase] Faraon planuje wielkie święto na cześć bóstwa [god] w [city_name] i potrzebuje towarów z twego miasta. Masz [time_allotted] miesięcy by wysłać [amount] [item]." }
  { key: PHRASE_great_festival_initial_announcement_C, text:	"[greeting] [player_name], [reason_phrase] miasto [city_name] prosi, byś wysłał [amount] [item] na wielki festiwal ku czci bóstwa [god]. Miasto potrzebuje tych towarów w ciągu [time_allotted] miesięcy." }
  { key: PHRASE_great_festival_reminder_P, text: "[greeting] [player_name], pozostało ci sześć miesięcy by wysłać [amount] [item] do [city_name] na wielki festiwal ku czci bóstwa [god]. Faraon będzie rozdrażniony, jeśli nie zastosujesz się do jego prośby." }
  { key: PHRASE_great_festival_reminder_C, text: "[greeting] [player_name], wielkie święto ku czci bóstwa [god] w [city_name] zbliża się szybko, a ty nie wysłałeś [amount] [item]. Pozostało ci 6 miesięcy na wysłanie towaru." }
  { key: PHRASE_great_festival_overdue_P, text: "[greeting] [player_name], nie dotrzymałeś terminu, a Faraon musiał urządzić Wielkie Święto ku czci bóstwa [god] bez twoich zapasów. Wyślij [amount] [item] do [city_name], a może rozwścieczony Faraon będzie skłonny ci przebaczyć." }
  { key: PHRASE_great_festival_overdue_C, text: "[greeting] [player_name], mieszkańcy [city_name] są niezadowoleni, że musieli zdobyć towar skądinąd na ich wielkie święto ku czci bóstwa [god]. Możesz uzyskać pewien stopień akceptacji, jeśli spróbujesz im zwrócić utracone [amount] [item]." }
  { key: PHRASE_great_festival_warning_P, text: "[greeting] [player_name], pozostało ci tylko sześć miesięcy by wysłać Faraonowi [amount] [item] do miasta [city_name], które potrzebowało towaru na wielkie święto ku czci bóstwa [god]. Biada temu, kto poczuje gorąco ognistego gniewu Faraona!" }
  { key: PHRASE_great_festival_warning_C, text: "[greeting] [player_name], [city_name] jest tobą sfrustrowane. Masz sześć miesięcy, aby wysłać [amount] [item], jeśli masz zamiar zachować choćby nadzieję na utrzymanie dobrych stosunków." }
  { key: PHRASE_great_festival_comply_reason_P_A, text: "ponieważ uczciłeś Faraona i bóstwo [god] przez wysłanie [amount] [item] do [city_name] na czas wielkiego święta," }
  { key: PHRASE_great_festival_comply_reason_P_B, text: "wytwornie uczciłeś Faraona i bóstwo [god] przez wysłanie [amount] [item] do [city_name] na czas wielkiego święta. Również," }
  { key: PHRASE_great_festival_comply_reason_P_C, text: "chociaż wspaniale uczciłeś Faraona i bóstwo [god] przez wysłanie [amount] [item] do [city_name] na czas wielkiego festiwalu," }
  { key: PHRASE_great_festival_comply_reason_C_A, text: "ponieważ pomogłeś [city_name] zorganizować wielki festiwal na cześć bóstwa [god] przez wysłanie [amount] [item]," }
  { key: PHRASE_great_festival_comply_reason_C_B, text: "pomogłeś [city_name] zorganizować wielki festiwal na cześć bóstwa [god] przez wysłanie [amount] [item], co zostało wielce docenione. Dodatkowo," }
  { key: PHRASE_great_festival_comply_reason_C_C, text: "chociaż pomogłeś [city_name] zorganizować wielki festiwal na cześć bóstwa [god] przez wysłanie [amount] [item]," }
  { key: PHRASE_great_festival_too_late_reason_P_A, text: "ponieważ wysłałeś [amount] [item] za późno na wielkie święto Faraona ku czci bóstwa [god] w [city_name]," }
  { key: PHRASE_great_festival_too_late_reason_P_B, text: "wysłałeś [amount] [item] za późno na wielkie święto Faraona ku czci bóstwa [god] w [city_name]. Dodatkowo," }
  { key: PHRASE_great_festival_too_late_reason_P_C, text: "mimo że [amount] [item] przybyły za późno na wielkie święto Faraona na cześć bóstwa [god] w [city_name], to skoro dołożyłeś starań," }
  { key: PHRASE_great_festival_too_late_reason_C_A, text: "ponieważ [amount] [item] wymagane przez [city_name] na wielkie święto ku czci bóstwa [god] nie przybyły na czas," }
  { key: PHRASE_great_festival_too_late_reason_C_B, text: "[amount] [item] wymagane przez [city_name] na wielki festiwal ku czci bóstwa [god] nie przybyła na czas. Także," }
  { key: PHRASE_great_festival_too_late_reason_C_C, text: "mimo że [amount] [item], które wysłałeś do [city_name] nie przybyły na czas na wielkie święto ku czci bóstwa [god], skoro zrobiłeś co mogłeś," }
  { key: PHRASE_great_festival_refuse_reason_P_A, text: "ponieważ zaniedbałeś wypełnienie prośby Faraona o [amount] [item] na wielkie święto bóstwa [god] w [city_name]," }
  { key: PHRASE_great_festival_refuse_reason_P_B, text: "zaniedbałeś wypełnienia prośby Faraona o [amount] [item] na wielkie święto bóstwa [god] w [city_name].  Także," }
  { key: PHRASE_great_festival_refuse_reason_P_C, text: "mimo twojego niepowodzenia w wypełnieniu prośby Faraona o [amount] [item] na wielkie święto bóstwa [god] w [city_name]," }
  { key: PHRASE_great_festival_refuse_reason_C_A, text: "ponieważ zlekceważyłeś [city_name] i prośbę o [amount] [item] na wielki festiwal ku czci bóstwa [god]," }
  { key: PHRASE_great_festival_refuse_reason_C_B, text: " zlekceważyłeś [city_name] i prośbę o [amount] [item] na wielki festiwal ku czci bóstwa [god].  Także," }
  { key: PHRASE_great_festival_refuse_reason_C_C, text: " chociaż zlekceważyłeś [city_name] i prośbę o [amount] [item] na wielki festiwal ku czci bóstwa [god]," }
  { key: PHRASE_great_festival_no_reason_P_A, text: "ponieważ Faraon żąda uczczenia bóstwa," }
  { key: PHRASE_great_festival_no_reason_P_B, text: "ponieważ [god] jest wciąż niezadowolony," }
  { key: PHRASE_great_festival_no_reason_P_C, text:  "" }
  { key: PHRASE_great_festival_no_reason_C_A, text: "ponieważ [city_name] doznało błogosławieństwa [god]," }
  { key: PHRASE_great_festival_no_reason_C_B, text: "ponieważ [god] jest wciąż niezadowolony," }
  { key: PHRASE_great_festival_no_reason_C_C, text:  "" }

  { key: PHRASE_project_title_P, text: 						"Budowla dla Faraona" }
  { key: PHRASE_project_title_C, text: 						"Projekt budowli" }
  { key: PHRASE_project_initial_announcement_P, text:		"[greeting] [player_name], [reason_phrase] Faraon buduje coś tak potężnego, że potrzebuje wysyłki [amount] [item] do [city_name] w ciągu [time_allotted] miesięcy. Czymkolwiek jest ten projekt, z pewnością doda Egiptowi chwały. " }
  { key: PHRASE_project_initial_announcement_C, text:		"[greeting] [player_name], [reason_phrase] miasto [city_name] prosi o pomoc w zrealizowaniu projektu znaczącej budowli w mieście. Wyślij [amount] [item] w ciągu [time_allotted] miesięcy." }
  { key: PHRASE_project_reminder_P, text: 					"[greeting] [player_name], Faraon jest bliski wpadnięcia w gniew. Nadal nie przesłałeś [amount] [item] do [city_name] na jego budowlę. Masz 6 miesięcy by zastosować się do prośby Faraona." }
  { key: PHRASE_project_reminder_C, text: 					"[greeting] [player_name], [city_name] potrzebuje [amount] [item] jeśli ma ukończyć budowlę monumentu. Prześlij zapasy w ciągu sześciu miesięcy, albo przywódcy miasta mogą się rozczarować." }
  { key: PHRASE_project_overdue_P, text: 					"[greeting] [player_name], Faraon myśli z obrzydzeniem o twojej bezczelności. Nie wysłałeś [amount] [item] do [city_name] na czas, by mógł ukończyć swój projekt budowli. Jeśli możesz wysłać ten towar, zrób to jak najszybciej, a może uda ci się zachować twarz." }
  { key: PHRASE_project_overdue_C, text: 					"[greeting] [player_name], [city_name] rozważa doniesienie na ciebie Faraonowi. Ponieważ nie przysłałeś [amount] [item] na czas, może nie być w stanie ukończyć projektu budowli. Jeśli mimo wszystko to wyślesz, [city_name] może jeszcze być w stanie ukończyć projekt i przemilczeć twoją bezczynność." }
  { key: PHRASE_project_warning_P, text: 					"[greeting] [player_name], nieukończony projekt tylko wprawi w zakłopotanie Faraona. Pozostało ci 6 miesięcy by wysłać [amount] [item] do [city_name] na zakończenie budowy. Jeśli go zawiedziesz, Faraon będzie z tobą dzielił swój wstyd." }
  { key: PHRASE_project_warning_C, text: 					"[greeting] [player_name], pozostało ci tylko 6 miesięcy by wysłać [amount] [item] do [city_name] dla ich projektu budowli. Jeśli nie wyślesz towaru, nie dowiesz się, co miasto mogłoby uczynć w zamian." }
  { key: PHRASE_project_comply_reason_P_A, text:  	  		"ponieważ [amount] [item], które przysłałeś były niezbędne dla ukończenia w porę projektu budowli Faraona w [city_name]," }
  { key: PHRASE_project_comply_reason_P_B, text:	  		"[amount] [item], które przysłałeś były niezbędne dla ukończenia w porę projektu budowli Faraona w [city_name]. Również" }
  { key: PHRASE_project_comply_reason_P_C, text:	  		"mimo że [amount] [item], które przysłałeś były niezbędne dla ukończenia w porę projektu budowli Faraona w [city_name]," }
  { key: PHRASE_project_comply_reason_C_A, text:  	  			"ponieważ pomogłeś [city_name] szczęśliwie ukończyć projekt według planu wysyłając [amount] [item]," }
  { key: PHRASE_project_comply_reason_C_B, text:	  "pomogłeś [city_name] szczęśliwie ukończyć projekt według planu wysyłając [amount] [item].  Nawiasem mówiąc," }
  { key: PHRASE_project_comply_reason_C_C, text:	  "chociaż pomogłeś [city_name] szczęśliwie ukończyć projekt według planu wysyłając [amount] [item]," }
  { key: PHRASE_project_too_late_reason_P_A, text:   "ponieważ opóźniłeś projekt budowli Faraona w [city_name] czekając zbyt długo z wysłaniem [amount] [item]," }
  { key: PHRASE_project_too_late_reason_P_B, text:	  "projekt budowli Faraona w [city_name] opóźnił się, ponieważ czekałeś zbyt długo z wysłaniem [amount] [item], o które cię proszono. Również" }
  { key: PHRASE_project_too_late_reason_P_C, text:	  "pomimo faktu, iż opóźniłeś projekt budowli Faraona w [city_name] czekając zbyt długo z wysłaniem [amount] [item], twój wysiłek został doceniony. I tak" }
  { key: PHRASE_project_too_late_reason_C_A, text:  	"ponieważ zwlekałeś i nie wysłałeś [city_name] [amount] [item]," }
  { key: PHRASE_project_too_late_reason_C_B, text:	  "zwlekałeś z wysłaniem [city_name] [amount] [item], którego potrzebowano. Nawiasem mówiąc," }
  { key: PHRASE_project_too_late_reason_C_C, text:	  "mimo że zwlekałeś z wysłaniem [city_name] [amount] [item] którego potrzebowano, twoje wysiłki zostały docenione i tak" }
  { key: PHRASE_project_refuse_reason_P_A, text:	"ponieważ odmówiłeś prośbie Faraona o [amount] [item], które miały pomóc w budowie monumentu w [city_name]," }
  { key: PHRASE_project_refuse_reason_P_B, text:	  "niemądrze postąpiłeś odmawiając prośbie Faraona o [amount] [item] dla jego ważnego przedsięwzięcia w [city_name]. Również" }
  { key: PHRASE_project_refuse_reason_P_C, text:	  "chociaż nie było mądrze odmówić prośbie Faraona o [amount] [item] dla jego ważnego przedsięwzięcia w [city_name] jak ty to zrobiłeś," }
  { key: PHRASE_project_refuse_reason_C_A, text: 	"ponieważ odtrąciłeś [city_name] i jego prośbę o [amount] [item]," }
  { key: PHRASE_project_refuse_reason_C_B, text:	  "odrzuciłeś [city_name] i jego prośbę o [amount] [item]. Dodatkowo" }
  { key: PHRASE_project_refuse_reason_C_C, text:	  "chociaż odrzuciłeś [city_name] i jego prośbę o [amount] [item]," }
  { key: PHRASE_project_no_reason_P_A, text:  	 	"uczcić jego wiele osiągnięć," }
  { key: PHRASE_project_no_reason_P_B, text:	  "ponieważ nadal jest wiele pracy do zrobienia" }
  { key: PHRASE_project_no_reason_P_C, text:	  "" }
  { key: PHRASE_project_no_reason_C_A, text:  	  "uczcić chwałę Egiptu," }
  { key: PHRASE_project_no_reason_C_B, text:	  "ponieważ nadal wiele trzeba zrobić" }
  { key: PHRASE_project_no_reason_C_C, text:	  "" }

  { key:PHRASE_famine_title_P, text: 					"Głód" }
  { key:PHRASE_famine_title_C, text: 					"Głód" }
  { key:PHRASE_famine_initial_announcement_P, text:	"[greeting] [player_name], [reason_phrase] głód chwyta miasto [city_name]. Faraon życzy sobie, byś przyszedł z pomocą. Masz [time_allotted] miesięcy by wysłać [amount] [item] do miasta i w ten sposób ulżyć jego cierpieniom." }
  { key:PHRASE_famine_initial_announcement_C, text:	"[greeting] [player_name], [reason_phrase] głód uderzył w [city_name] i jego ludzie umierają z głodu. Wyślij [amount] [item] w ciągu [time_allotted] miesięcy. W grę wchodzi ludzkie życie!" }
  { key:PHRASE_famine_reminder_P, text: 				"[greeting] [player_name], Faraon wątpi, czy masz serce. Nadal nie wysłałeś [amount] [item] do [city_name], kiedy jego mieszkańcy są w tak pilnej potrzebie. Pozostało ci tylko 6 miesięcy by wypełnić prośbę Faraona." }
  { key:PHRASE_famine_reminder_C, text: 				"[greeting] [player_name], mieszkańcy [city_name] wyją z głodu, a ty nadal nie wysłałeś [amount] [item]. Prześlij zapasy w ciągu 6 miesięcy lub wycie z głodu zostanie zastąpione lamentem nad zmarłymi." }
  { key:PHRASE_famine_overdue_P, text: 				"[greeting] [player_name], Faraon myśli, ze jesteś podły jak żmija. Nie zrobiłeś nic by zaspokoić głód twych rodaków. Nadal możesz wysłać [amount] [item] do [city_name] i zrehabilitować się w oczach Faraona." }
  { key:PHRASE_famine_overdue_C, text: 				"[greeting] [player_name], żałosne wołania z głodu najwyraźniej wpadły do głuchych uszu. Nie wysłałeś [amount] [item] do [city_name] na czas. Lepiej późno niż wcale... jeśli wyślesz żywność, może jeszcze przyniesiesz ulgę, jeżeli został ktokolwiek, komu mógłbyś ją przynieść." }
  { key:PHRASE_famine_warning_P, text: 				"[greeting] [player_name], jeśli nie wyślesz [amount] [item] do [city_name] w ciągu 6 miesięcy, nie zrobisz nic dobrego. Faraon spojrzy z dezaprobatą na twą nieżyczliwość, jeśli zaniedbasz tę sprawę." }
  { key:PHRASE_famine_warning_C, text: 				"[greeting] [player_name], mieszkańcy [city_name] zastanawiają się, czy masz ciężkie serce. Pozostało ci tylko 6 miesięcy by wysłać [amount] [item] aby ulżyć ich cierpieniom. Jeśli im odmówisz, będziesz miał ich na sumieniu." }
  { key:PHRASE_famine_comply_reason_P_A, text:  			"ponieważ szybko wysłałeś [amount] [item] w odpowiedzi na wołania [city_name], jak rozkazał Faraon," }
  { key:PHRASE_famine_comply_reason_P_B, text:	  		"szybko wysłałeś [amount] [item] w odpowiedzi na prośbę [city_name], jak rozkazał Faraon. To było szlachetne i mądre. Teraz," }
  { key:PHRASE_famine_comply_reason_P_C, text:	  " chociaż byłeś punktualny w wysłaniu [amount] [item] w odpowiedzi na potrzeby [city_name] jak rozkazał Faraon, wciąż" }
  { key:PHRASE_famine_comply_reason_C_A, text: 	"ponieważ [amount] [item], które przysłałeś wypełniły brzuchy mieszkańców [city_name] podczas głodu," }
  { key:PHRASE_famine_comply_reason_C_B, text:	  "[amount] [item], które wysłałeś miastu [city_name] wypełniło brzuchy jego ludzi podczas głodu. Wezyrowie donoszą, że " }
  { key:PHRASE_famine_comply_reason_C_C, text:	  "chociaż [amount] [item], które wysłałeś mieszkańcom [city_name] pomogło im poradzić sobie z głodem, wciąż" }
  { key:PHRASE_famine_too_late_reason_P_A, text:	"ponieważ pozwoliłeś ludziom Faraona w [city_name] cierpieć zbyt długo i zwlekałeś z przysłaniem [amount] [item]," }
  { key:PHRASE_famine_too_late_reason_P_B, text:	  "pozwoliłeś ludziom Faraona w [city_name] cierpieć zbyt długo i zwlekałeś z przysłaniem [amount] [item], których potrzebowali. Wezyrowie donoszą, że " }
  { key:PHRASE_famine_too_late_reason_P_C, text:	  "chociaż pozwoliłeś ludziom Faraona w [city_name] cierpieć zbyt długo i zwlekałeś z przysłaniem [amount] [item], których potrzebowali, okazało się to być pewną pomocą, tak więc" }
  { key:PHRASE_famine_too_late_reason_C_A, text:  	 	"ponieważ zbyt długo zajęło ci wysłanie [amount] [item] by zapewnić ulgę mieszkańcom [city_name]," }
  { key:PHRASE_famine_too_late_reason_C_B, text:	  "o wiele za długo zajęło ci wysłanie [amount] [item] by zapewnić ulgę mieszkańcom [city_name], a ich cierpienie było wielkie. Jakby tego było mało," }
  { key:PHRASE_famine_too_late_reason_C_C, text:	  "chociaż wysłanie [amount] [item] do [city_name] zajęło ci zbyt dużo czasu, żywność pomogła złagodzić nieco efekty głodu i tak" }
  { key:PHRASE_famine_refuse_reason_P_A, text:  	 	"ponieważ unikałeś Faraona i jego ludu w [city_name] podczas głodu poprzez odmowę wysłania [amount] [item]," }
  { key:PHRASE_famine_refuse_reason_P_B, text:	  "unikałeś Faraona i jego ludu w [city_name] podczas głodu poprzez odmowę wysłania [amount] [item]. To było okrutne i bezmyślne. Wezyrowie donoszą, że" }
  { key:PHRASE_famine_refuse_reason_P_C, text:	  "unikałeś Faraona i jego ludu w [city_name] podczas głodu, poprzez odmowę wysłania [amount] [item], ale mimo tego " }
  { key:PHRASE_famine_refuse_reason_C_A, text:			"ponieważ odwróciłeś się plecami do mieszkańców [city_name] podczas głodu i odmówiłeś [amount] [item]," }
  { key:PHRASE_famine_refuse_reason_C_B, text:	  "odwróciłeś się plecami do mieszkańców [city_name] podczas głodu i odmówiłeś [amount] [item]. Wezyrowie donoszą, że" }
  { key:PHRASE_famine_refuse_reason_C_C, text:	  "mimo że odwróciłeś się plecami do ludzi z [city_name] podczas głodu i odmówiłeś [amount] [item]," }
  { key:PHRASE_famine_no_reason_P_A, text:  	 	"Fortuna nie sprzyja ludowi Faraona i" }
  { key:PHRASE_famine_no_reason_P_B, text:	  "kłopoty nasilają się, gdy" }
  { key:PHRASE_famine_no_reason_P_C, text:	  "" }
  { key:PHRASE_famine_no_reason_C_A, text:  	"mieszkańcy [city_name] tracą nadzieję na " }
  { key:PHRASE_famine_no_reason_C_B, text:	  "kłopoty nasilają się, gdy " }
  { key:PHRASE_famine_no_reason_C_C, text:	  "" }

  { key:PHRASE_threat_title_P, text: 					"Wymuszenie Faraona" }
  { key:PHRASE_threat_title_C, text: 					"Wymuszenie innego miasta" }
  { key:PHRASE_threat_initial_announcement_P, text:	"[greeting] [player_name], [reason_phrase] Faraon rozkazuje ci przesłać [amount] [item] do [city_name] w ciągu [time_allotted] miesięcy. W przeciwnym razie zaatakuje twoje miasto." }
  { key:PHRASE_threat_initial_announcement_C, text:	"[greeting] [player_name], [reason_phrase] miasto [city_name] nakazuje ci przesłanie [amount] [item] w ciągu [time_allotted] miesięcy. Jeśli odmówisz, [city_name] wyśle na ciebie swoją armię." }
  { key:PHRASE_threat_reminder_P, text: 				"[greeting] [player_name], dumny Faraon mobilizuje swe wojska i wkrótce wskaże im cel - twoje miasto. Powinieneś wysłać [amount] [item] do [city_name] w ciągu 6 miesięcy by uniknąć nieprzyjemności." }
  { key:PHRASE_threat_reminder_C, text: 				"[greeting] [player_name], armia [city_name] zbiera się na wojnę, oczekując dobrej walki. Jeśli wyślesz [amount] [item] w ciągu 6 miesięcy, władze miasta przerwą operację, a ich żołnierze będą rozczarowani." }
  { key:PHRASE_threat_overdue_P, text: 				"[greeting] [player_name], twój czas się skończył, a Faraon jest spragniony krwi. Nadal masz szansę utrzymania jego sił na dystans, jeśli wyślesz [amount] [item] do [city_name] tak szybko jak możesz." }
  { key:PHRASE_threat_overdue_C, text: 				"[greeting] [player_name], okrzyki wojenne słychać w całym [city_name] gdy przygotowuje się do zniszczenia twego miasta. Wyślij [amount] [item] do [city_name] tak szybko jak to możliwe, a może zostanie ci okazana łaska." }
  { key:PHRASE_threat_warning_P, text: 				"[greeting] [player_name], chełpliwy Faraon z niecierpliwością oczekuje wzięcia siłą tego, czego nie chciałeś mu dać po dobroci. Jego armia jest dobrze przygotowana, ale możesz ocalić swoje miasto od rzezi, jeśli wyślesz mu [amount] [item] w ciągu 6 miesięcy. W przeciwnym razie przygotuj się na rozlew krwi." }
  { key:PHRASE_threat_warning_C, text: 				"[greeting] [player_name], potężne siły [city_name] są gotowe do wymarszu. Jeśli wyślesz [amount] [item] w ciągu 6 miesięcy, napastnicy mogą dać spokój twemu miastu." }
  { key:PHRASE_threat_comply_reason_P_A, text: 			"ponieważ poddałeś się woli Faraona i wysłałeś [amount] [item] do [city_name]," }
  { key:PHRASE_threat_comply_reason_P_B, text:	  "poddałeś się woli Faraona i wysłałeś [amount] [item] do [city_name]. Wezyrowie donoszą, że" }
  { key:PHRASE_threat_comply_reason_P_C, text:	  "mimo że zrobiłeś dla [city_name] to, czego żądał Faraon," }
  { key:PHRASE_threat_comply_reason_C_A, text:  "ponieważ pogodziłeś się z rozkazami [city_name] i wysłałeś [amount] [item]," }
  { key:PHRASE_threat_comply_reason_C_B, text:	  "pogodziłeś się z rozkazami [city_name] i wysłałeś [amount] [item]. Wygląda na to, że" }
  { key:PHRASE_threat_comply_reason_C_C, text:	  "mimo że poddałeś się żądaniom [city_name] na [amount] [item], to" }
  { key:PHRASE_threat_too_late_reason_P_A, text:  	 "opóźnienie w wysłaniu [amount] [item] do [city_name] jako wystawienia na próbę cierpliwości Faraona i z tego powodu" }
  { key:PHRASE_threat_too_late_reason_P_B, text:	  "opóźnienie w wysłaniu [amount] [item] do [city_name] jako wystawienia na próbę cierpliwości Faraona. W innych sprawach:" }
  { key:PHRASE_threat_too_late_reason_P_C, text:	  "opóźnienie w wysłaniu [amount] [item] do [city_name] jako wystawienia na próbę cierpliwości Faraona, ale mimo wszystko twoje wysiłki zostały docenione. Dlatego" }
  { key:PHRASE_threat_too_late_reason_C_A, text: 		"ponieważ nie wykonałeś nakazu [city_name] i nie wysłałeś szybko [amount] [item]," }
  { key:PHRASE_threat_too_late_reason_C_B, text:	  "musiałeś nie zrozumieć powagi sytuacji [city_name], skoro nie wysłałeś szybko [amount] [item]. Ale to już przeszłość," }
  { key:PHRASE_threat_too_late_reason_C_C, text:	  "wiele ryzykowałeś nie wysyłając natychmiast [amount] [item] do [city_name] tak jak nakazali. Mimo wszystko, skoro się zastosowałeś," }
  { key:PHRASE_threat_refuse_reason_P_A, text:		"ponieważ przeciwstawiłeś się rozkazowi Faraona i nie wysłałeś [amount] [item] do [city_name]," }
  { key:PHRASE_threat_refuse_reason_P_B, text:	  "przeciwstawiłeś się rozkazowi Faraona i nie wysłałeś [amount] [item] do [city_name]. Dodatkowo," }
  { key:PHRASE_threat_refuse_reason_P_C, text:	  "mimo twojej odmowy i wzięcia pod uwagę zagrożenia od Faraona żądającego byś wysłał [amount] [item] do [city_name]," }
  { key:PHRASE_threat_refuse_reason_C_A, text:		"ponieważ świadomie zabiegałeś o niebezpieczeństwo, gdy odmówiłeś wysłania [amount] [item] do [city_name]," }
  { key:PHRASE_threat_refuse_reason_C_B, text:	  "świadomie zabiegałeś o niebezpieczeństwo gdy odmówiłeś wysłania [amount] [item] do [city_name]. Powinieneś być również świadom, że" }
  { key:PHRASE_threat_refuse_reason_C_C, text:	  "chociaż niewątpliwie zabiegałeś o niebezpieczeństwo gdy odmówiłeś wysłania [amount] [item] do [city_name]," }
  { key:PHRASE_threat_no_reason_P_A, text:  	 	"ponieważ Faraon jest w okropnym nastroju," }
  { key:PHRASE_threat_no_reason_P_B, text:	  "jako że okropny nastrój Faraona wydaje się nie mieć końca," }
  { key:PHRASE_threat_no_reason_P_C, text:	  "" }
  { key:PHRASE_threat_no_reason_C_A, text:  	 	 				"ponieważ [city_name] pożąda chwały," }
  { key:PHRASE_threat_no_reason_C_B, text:	  "wydaje się, że [city_name] nigdy nie będzie usatysfakcjonowane," }
  { key:PHRASE_threat_no_reason_C_C, text:	  "" }

  { key:PHRASE_eg_city_falls_title, text: 						"Miasto egipskie upadło" }
  { key:PHRASE_eg_city_falls_initial_announcement, text:		"[greeting] [player_name], [reason_phrase] potężne miasto [city_name] poddało się naszym wrogom." }
  { key:PHRASE_eg_city_falls_reason_A, text:  	 					"ponieważ [city_name] poddało się armii wroga," }
  { key:PHRASE_eg_city_falls_reason_B, text:	  "[city_name] poddało się obcej armii. Co więcej," }
  { key:PHRASE_eg_city_falls_reason_C, text:	  "mimo że [city_name] poddało się najeźdźczym siłom," }
  { key:PHRASE_eg_city_falls_no_reason_A, text:  		"biada [city_name]:" }
  { key:PHRASE_eg_city_falls_no_reason_B, text:	  "wydaje się, że kłopotom w [city_name] nie ma końca, bowiem" }
  { key:PHRASE_eg_city_falls_no_reason_C, text:	  "" }

  { key:PHRASE_foreign_city_conquered_title, text: 					"Obce miasto zdobyte" }
  { key:PHRASE_foreign_city_conquered_initial_announcement, text:		"[greeting] [player_name], [reason_phrase] Egipt zdobył renomowane miasto [city_name], rozszerzając nasze wpływy jeszcze dalej!" }
  { key:PHRASE_foreign_city_conquered_reason_A, text: 				"ponieważ obce miasto [city_name] zostało podbite przez nasze wojska," }
  { key:PHRASE_foreign_city_conquered_reason_B, text:	  "obce miasto [city_name] zostało podbite przez nasze wojska. Teraz" }
  { key:PHRASE_foreign_city_conquered_reason_C, text:	  "mimo że obce miasto [city_name] zostało zajęte przez nasze wojska," }
  { key:PHRASE_foreign_city_conquered_no_reason_A, text:  	"ze względu na siłę naszej armii," }
  { key:PHRASE_foreign_city_conquered_no_reason_B, text:	  " siła naszego królestwa nadal rośnie. Teraz" }
  { key:PHRASE_foreign_city_conquered_no_reason_C, text:	  "" }

  { key:PHRASE_route_opened_title, text: 						"Dostępny nowy szlak handlowy" }
  { key:PHRASE_route_opened_initial_announcement, text:		"[greeting] [player_name], [reason_phrase] nowy szlak handlowy do [city_name] został otwarty." }
  { key:PHRASE_route_opened_reason_A, text:  	 				"ponieważ został otwarty nowy szlak handlowy do [city_name]," }
  { key:PHRASE_route_opened_reason_B, text:	  				"nowy szlak handlowy do [city_name] został otworzony i" }
  { key:PHRASE_route_opened_reason_C, text:	  				"Mimo że handel z [city_name] jest teraz możliwy," }
  { key:PHRASE_route_opened_no_reason_A, text:  	 			"dzięki działalności dyplomatycznej," }
  { key:PHRASE_route_opened_no_reason_B, text:	  "zmiany 'wiszą w powietrzu', bowiem" }
  { key:PHRASE_route_opened_no_reason_C, text:	  "" }

  { key:PHRASE_route_closed_title, text:  					"Szlak handlowy zamknięty" }
  { key:PHRASE_route_closed_initial_announcement, text:     "[greeting] [player_name], [reason_phrase] szlak handlowy do [city_name] został zamknięty." }
  { key:PHRASE_route_closed_reason_A, text:   	 					"ponieważ szlak handlowy do [city_name] został zamknięty," }
  { key:PHRASE_route_closed_reason_B, text: 	  "szlak handlowy do [city_name] został zamknięty, a co więcej," }
  { key:PHRASE_route_closed_reason_C, text: 	  "chociaż szlak handlowy do [city_name] został zamknięty," }
  { key:PHRASE_route_closed_no_reason_A, text:   	 				"ze względu na niestabilność polityczną," }
  { key:PHRASE_route_closed_no_reason_B, text: 	  "to powinno zostać przewidziane. Wydaje się " }
  { key:PHRASE_route_closed_no_reason_C, text: 	  "" }

  { key:PHRASE_trade_city_siege_title, text:  							"Miasto handlowe oblężone" }
  { key:PHRASE_trade_city_siege_announcement, text: 			"[greeting] [player_name], [reason_phrase] wyniszczające oblężenie dotknęło właśnie miasta [city_name]." }
  { key:PHRASE_trade_city_siege_reason_A, text:   						"ponieważ miasto [city_name] jest oblegane," }
  { key:PHRASE_trade_city_siege_reason_B, text: 	  "miasto [city_name] jest oblegane i" }
  { key:PHRASE_trade_city_siege_reason_C, text: 	  "chociaż miasto [city_name] jest oblegane," }
  { key:PHRASE_trade_city_siege_no_reason_A, text:   		"zwiadowcy wojskowi przynoszą straszne wieści.  Wygląda na to, że" }
  { key:PHRASE_trade_city_siege_no_reason_B, text: 	  "nie widać końca ich kłopotów, gdyż" }
  { key:PHRASE_trade_city_siege_no_reason_C, text: 	  "" }

  { key:PHRASE_eg_city_saved_title, text: 					"Miasto egipskie uratowane" }
  { key:PHRASE_eg_city_saved_initial_announcement, text:	"[greeting] [player_name], [reason_phrase] [city_name] zostało ocalone przed ruiną i zniszczeniem. " }
  { key:PHRASE_eg_city_saved_reason_A, text:  	 				"ponieważ [city_name] zostało ocalone przed zniszczeniem," }
  { key:PHRASE_eg_city_saved_reason_B, text:	  "[city_name] zostało ocalone przed zniszczeniem!  Teraz," }
  { key:PHRASE_eg_city_saved_reason_C, text:	  "even though [city_name] zostało ocalone przed potężnym wrogiem," }
  { key:PHRASE_eg_city_saved_no_reason_A, text:  			"w związku z mężnym wysiłkiem części egipskiej armii," }
  { key:PHRASE_eg_city_saved_no_reason_B, text:	  "fale wojny zwracają się tam i z powrotem, na razie" }
  { key:PHRASE_eg_city_saved_no_reason_C, text:	  "" }

  { key:PHRASE_battle_won_title, text:  					"Zwycięstwo w bitwie" }
  { key:PHRASE_battle_won_initial_announcement, text: 		"[greeting] [player_name], [reason_phrase] armia egipska zwyciężyła!" }
  { key:PHRASE_battle_won_reason_A, text:   	 		"ponieważ nasze siły triumfowały w odległej bitwie pod [city_name]," }
  { key:PHRASE_battle_won_reason_B, text: 	  "nasze siły triumfowały w odległej bitwie pod [city_name]. Teraz" }
  { key:PHRASE_battle_won_reason_C, text: 	  "mimo że nasze siły zwyciężyły w odległej bitwie pod [city_name]" }
  { key:PHRASE_battle_won_no_reason_A, text:   		"w związku z wysokim morale dobrze wyszkolonych oddziałów wojskowych w odległym mieście [city_name]," }
  { key:PHRASE_battle_won_no_reason_B, text: 	  "wydaje się, że cuda nigdy nie ustaną, dla [city_name]" }
  { key:PHRASE_battle_won_no_reason_C, text: 	  "" }

  { key:PHRASE_battle_lost_title, text:  					"Armia egipska pokonana!" }
  { key:PHRASE_battle_lost_initial_announcement, text: 		"[greeting] [player_name], [reason_phrase] armia egipska została pokonana pod [city_name]. " }
  { key:PHRASE_battle_lost_reason_A, text:   	 					"ponieważ Egipt przegrał bitwę ze swymi wrogami pod [city_name]," }
  { key:PHRASE_battle_lost_reason_B, text: 	  "Egipt przegrał bitwę pod [city_name]. Co więcej," }
  { key:PHRASE_battle_lost_reason_C, text: 	  "mimo że Egipt przegrał bitwę pod [city_name]," }
  { key:PHRASE_battle_lost_no_reason_A, text:   	"wielkie nieszczęście spadło na wojska, bowiem " }
  { key:PHRASE_battle_lost_no_reason_B, text: 	  "wojna jest tak strasznie nieprzewidywalna. Niestety " }
  { key:PHRASE_battle_lost_no_reason_C, text: 	  "" }

  { key:PHRASE_acknowledgement_title, text: 					"Potwierdzenie uległości" }
  { key:PHRASE_acknowledgement_initial_announcement, text:		"[greeting] [player_name], [reason_phrase] miasto jest bezpieczne... na razie." }
  { key:PHRASE_acknowledgement_reason_A, text:  	 			"ponieważ posłusznie poddałeś się groźbie," }
  { key:PHRASE_acknowledgement_reason_B, text:	  				"posłusznie poddałeś się groźbie," }
  { key:PHRASE_acknowledgement_reason_C, text:	  				"mimo że posłusznie poddałeś się groźbie," }
  { key:PHRASE_acknowledgement_no_reason_A, text:				"w związku ze zmianą ducha," }
  { key:PHRASE_acknowledgement_no_reason_B, text:	  			"nie ma nic pewnego, ale" }
  { key:PHRASE_acknowledgement_no_reason_C, text:	  			"" }

  { key: PHRASE_pharaoh_attacks_you_title, text: 					"Armia Faraona atakuje" }
  { key: PHRASE_pharaoh_attacks_you_initial_announcement, text:		"[greeting] [player_name], [reason_phrase] armia Faraona wyruszyła i dotrze do twego miasta za [time_until_attack] miesięcy." }
  { key: PHRASE_pharaoh_attacks_you_2year_reminder, text:			"[greeting] [player_name], [reason_phrase] armia Faraona jest coraz bliżej i dotrze do twego miasta za dwa lata." }
  { key: PHRASE_pharaoh_attacks_you_1year_reminder, text:			"[greeting] [player_name], [reason_phrase] żołnierze Faraona gotują się do bitwę, zaś do twego miasta dotrą dopiero za rok." }
  { key: PHRASE_pharaoh_attacks_you_6month_warning, text:			"[greeting] [player_name], [reason_phrase] armia Faraona nie może doczekać się ataku na ciebie, a do twego miasta dotrze za sześć miesięcy." }
  { key: PHRASE_pharaoh_attacks_you_1month_warning, text:			"[greeting] [player_name], [reason_phrase] niech bogowie nas ocalą, gdyż armia Faraona znajduje się tylko jeden miesiąc drogi stąd!" }
  { key: PHRASE_pharaoh_attacks_you_city_attacked_alert, text:  	"[greeting] [player_name], armia Faraona jest tuż!" }
  { key: PHRASE_pharaoh_attacks_you_reason_A, text:  	 	 		"ponieważ twoje miasto zostało zaatakowane przez armię Faraona," }
  { key: PHRASE_pharaoh_attacks_you_reason_B, text:	  				"twoje miasto zostało zaatakowane przez armię Faraona. Co więcej" }
  { key: PHRASE_pharaoh_attacks_you_reason_C, text:	  				"mimo że twoje miasto zostało zaatakowane przez armię Faraona," }
  { key: PHRASE_pharaoh_attacks_you_no_reason_A, text:  	 		"czasem Faraon działa z sobie tylko znanych powodów." }
  { key: PHRASE_pharaoh_attacks_you_no_reason_B, text:	  			"Faraon jest nieprzewidywalny. Teraz," }
  { key: PHRASE_pharaoh_attacks_you_no_reason_C, text:	  			"ponieważ twoja pozycja w królestwie spadła tak nisko," }
  { key: PHRASE_pharaoh_attacks_you_because_of_low_kingdom, text:		"twoja pozycja w Królestwie całkowicie upadła. Być może kolejne dary dla ludu Egiptu zdołają jeszcze odwrócić bieg wydarzeń, choć nawet teraz" }

  { key: PHRASE_eg_city_attacks_you_title, text: 					"Armia egipska atakuje" }
  { key: PHRASE_eg_city_attacks_you_initial_announcement, text:		"[greeting] [player_name], [reason_phrase] armia egipska przygotowała swe szeregi do wojny  i dojdzie do twojego miasta w ciągu [time_until_attack] miesięcy." }
  { key: PHRASE_eg_city_attacks_you_2year_reminder, text:			"[greeting] [player_name], [reason_phrase] armia egipska rozpoczęła marsz w kierunku twojego miasta i dotrze do niego w ciągu dwóch lat.    " }
  { key: PHRASE_eg_city_attacks_you_1year_reminder, text:			"[greeting] [player_name], [reason_phrase] twoje miasto ucierpi od szturmu egipskiej armii za rok." }
  { key: PHRASE_eg_city_attacks_you_6month_warning, text:			"[greeting] [player_name], [reason_phrase] armia egipska zbliża się i dotrze do twego miasta za 6 miesięcy. " }
  { key: PHRASE_eg_city_attacks_you_1month_warning, text:			"[greeting] [player_name], [reason_phrase] armia egipska zbliża się do twych granic i dotrze do miasta za miesiąc." }
  { key: PHRASE_eg_city_attacks_you_city_attacked_alert, text:  	"[greeting] [player_name], potężna armia egipska nadciąga!" }
  { key: PHRASE_eg_city_attacks_you_reason_A, text:  	 	 		"ponieważ twoje miasto zostało zaatakowane przez armię egipską," }
  { key: PHRASE_eg_city_attacks_you_reason_B, text:	  				"armia egipska zaatakowała twoje miasto! Dodatkowo" }
  { key: PHRASE_eg_city_attacks_you_reason_C, text:	  				"mimo że twoje miasto zostało zaatakowane przez egipską armię," }
  { key: PHRASE_eg_city_attacks_you_no_reason_A, text:  	 		"strzeż się:" }
  { key: PHRASE_eg_city_attacks_you_no_reason_B, text:	  			"nadszedł czas wojny, bowiem" }
  { key: PHRASE_eg_city_attacks_you_no_reason_C, text:	  			"ponieważ twoja reputacja w królestwie jest tak niska," }
  { key: PHRASE_eg_city_attacks_you_because_of_low_kingdom, text:		"twoja pozycja w Królestwie całkowicie upadła. Być może kolejne dary dla ludu Egiptu zdołają jeszcze odwrócić bieg wydarzeń, choć nawet teraz" }

  { key: PHRASE_foreign_army_attacks_you_title, text: 					"Obca armia nadchodzi" }
  { key: PHRASE_foreign_army_attacks_you_initial_announcement, text:	"[greeting] [player_name], [reason_phrase] [a_foreign_army] nadciąga i dojdzie do miasta w ciągu [time_until_attack] miesięcy." }
  { key: PHRASE_foreign_army_attacks_you_2year_reminder, text: 			"[greeting] [player_name], [reason_phrase] w ciągu dwóch lat [a_foreign_army] dojdzie do twych bram." }
  { key: PHRASE_foreign_army_attacks_you_1year_reminder, text: 			"[greeting] [player_name], [reason_phrase] [a_foreign_army] najedzie twoje ziemie za rok." }
  { key: PHRASE_foreign_army_attacks_you_6month_warning, text: 			"[greeting] [player_name], [reason_phrase] [a_foreign_army] dotrze do twojego miasta za sześć miesięcy. Przygotuj się na ich przybycie." }
  { key: PHRASE_foreign_army_attacks_you_1month_Warning, text: 			"[greeting] [player_name], [reason_phrase] [a_foreign_army] dotrze do twojego miasta za miesiąc. Strzeż się!" }
  { key: PHRASE_foreign_army_attacks_you_city_attacked_alert, text:  	"[greeting] [player_name], [a_foreign_army] nadciąga i jest zdeterminowana żeby zniszczyć miasto!" }
  { key: PHRASE_foreign_army_attacks_you_reason_A, text:  	 	 		"ponieważ twoje miasto jest atakowane przez [a_foreign_army]," }
  { key: PHRASE_foreign_army_attacks_you_reason_B, text:	  			"twoje miasto zostało zaatakowane przez [a_foreign_army] i teraz" }
  { key: PHRASE_foreign_army_attacks_you_reason_C, text:	  			"pomimo że twoje miasto zostało zaatakowane przez [a_foreign_army]," }
  { key: PHRASE_foreign_army_attacks_you_no_reason_A, text:  	 		"nieprzyjaciele dążą do ekspansji, dlatego" }
  { key: PHRASE_foreign_army_attacks_you_no_reason_B, text:	  "wydaje się, że zawsze jest ten problem, bowiem " }
  { key: PHRASE_foreign_army_attacks_you_no_reason_C, text:	  "" }

  { key: PHRASE_rating_change_title_I, text: 					"Pozycja w królestwie rośnie" }
  { key: PHRASE_rating_change_initial_announcement_I, text: 	"[greeting] [player_name], [reason_phrase] stałeś się bardziej popularny wśród Egipcjan, a ocena królestwa wzrosła." }
  { key: PHRASE_rating_change_reason_I_A, text:  	 	 		"ponieważ twoja reputacja w królestwie ostatnio wzrosła," }
  { key: PHRASE_rating_change_reason_I_B, text:	  "twoja reputacja w królestwie wzrosła. Teraz" }
  { key: PHRASE_rating_change_reason_I_C, text:	  "twoja reputacja w królestwie wzrosła, ale" }
  { key: PHRASE_rating_change_no_reason_I_A, text:		"ponieważ czasy są dobre," }
  { key: PHRASE_rating_change_no_reason_I_B, text:	  "to dobre wieści, bowiem" }
  { key: PHRASE_rating_change_no_reason_I_C, text:	  "skutki rozwoju twojego miasta są wielce doceniane przez lud Egiptu. W efekcie" }
  { key: PHRASE_rating_change_title_D, text: 					"Pozycja w królestwie spada" }
  { key: PHRASE_rating_change_initial_announcement_D, text: 	"[greeting] [player_name], [reason_phrase] Egipcjanie są z ciebie niezadowoleni, a opinia o twoim mieście spadła." }
  { key: PHRASE_rating_change_reason_D_A, text:  	 	 		"ponieważ wskaźnik królestwa spadł tak nisko," }
  { key: PHRASE_rating_change_reason_D_B, text:	  				"twoja popularność w królestwie spada, a teraz" }
  { key: PHRASE_rating_change_reason_D_C, text:	  				"mimo że stajesz się coraz mniej popularny w królestwie," }
  { key: PHRASE_rating_change_no_reason_D_A, text:  			"ze względu na niezadowolenie w królestwie," }
  { key: PHRASE_rating_change_no_reason_D_B, text:	  "to złe wieści, bowiem" }
  { key: PHRASE_rating_change_no_reason_D_C, text:	  "twoi rodacy nie aprobują twych gwałtownych metod działania. W rezultacie" }

  { key:PHRASE_price_change_title_I, text: 					"Wzrost cen" }
  { key:PHRASE_price_change_initial_announcement_I, text:		"[greeting] [player_name], [reason_phrase] cena [item] wzrosła. Importowanie tego towaru jest teraz droższe, ale eksportowanie go może zwiększyć zysk." }
  { key:PHRASE_price_change_reason_I_A, text:  	 	 		"ponieważ cena [item] wzrosła," }
  { key:PHRASE_price_change_reason_I_B, text:	  "cena [item] wzrosła, a co więcej" }
  { key:PHRASE_price_change_reason_I_C, text:	  "mimo że ceny wzrosły," }
  { key:PHRASE_price_change_no_reason_I_A, text:   	"z powodu ograniczonych zapasów na całym świecie," }
  { key:PHRASE_price_change_no_reason_I_B, text:	  "podczas gdy rynek nadal zmienia ceny" }
  { key:PHRASE_price_change_no_reason_I_C, text:	  "" }
  { key:PHRASE_price_change_title_D, text: 					"Obniżka cen" }
  { key:PHRASE_price_change_initial_announcement_D, text:		"[greeting] [player_name], [reason_phrase] cena [item] spadła. Zmniejszy to zysk, jaki osiągniesz eksportując ten towar." }
  { key:PHRASE_price_change_reason_D_A, text:  	 	 	"ponieważ cena [item] spadła," }
  { key:PHRASE_price_change_reason_D_B, text:	  "ceny spadły, a co więcej" }
  { key:PHRASE_price_change_reason_D_C, text:	  "pomimo spadku cen," }
  { key:PHRASE_price_change_no_reason_D_A, text:  		"z powodu nadmiaru towaru w królestwie," }
  { key:PHRASE_price_change_no_reason_D_B, text:	  "podczas gdy rynek nadal się zmienia" }
  { key:PHRASE_price_change_no_reason_D_C, text:	  "" }

  { key: PHRASE_demand_change_title_I, text: 					"Ożywienie gospodarcze" }
  { key: PHRASE_demand_change_initial_announcement_I, text: 	"[greeting] [player_name], [reason_phrase] [city_name] ma zamiar zwiększyć obrót [item]." }
  { key: PHRASE_demand_change_reason_I_A, text:  	 			"ponieważ [city_name] ma zamiar zwiększyć obrót [item]," }
  { key: PHRASE_demand_change_reason_I_B, text:	  "[city_name] pragnie teraz handlować większą ilością [item]. Co więcej," }
  { key: PHRASE_demand_change_reason_I_C, text:	  "mimo że [city_name] pragnie handlować większa ilością [item]," }
  { key: PHRASE_demand_change_no_reason_I_A, text:  	"ponieważ [city_name] rozrasta się," }
  { key: PHRASE_demand_change_no_reason_I_B, text:	  "czasy się zmieniają, a" }
  { key: PHRASE_demand_change_no_reason_I_C, text:	  "" }
  { key: PHRASE_demand_change_title_D, text: 					"Załamanie gospodarcze" }
  { key: PHRASE_demand_change_initial_announcement_D, text: 	"[greeting] [player_name], [reason_phrase] [city_name] zdecydowało ograniczyć handel [item]." }
  { key: PHRASE_demand_change_reason_D_A, text:  	 			"ponieważ [city_name] nie handluje tak dużą ilością [item]," }
  { key: PHRASE_demand_change_reason_D_B, text:	  "[city_name] nie handluje tak dużą ilością, a" }
  { key: PHRASE_demand_change_reason_D_C, text:	  "mimo że [city_name] nie handluje tak dużą ilością," }
  { key: PHRASE_demand_change_no_reason_D_A, text:			"ponieważ mieszkańcy [city_name] wyprowadzają się," }
  { key: PHRASE_demand_change_no_reason_D_B, text:	  "czasy się zmieniają, i" }
  { key: PHRASE_demand_change_no_reason_D_C, text:	  "" }

  { key: PHRASE_earthquake_title, text: 					"Trzęsienie ziemi!" }
  { key: PHRASE_earthquake_initial_announcement, text: 		"[greeting] [player_name], [reason_phrase] piasek usunął się spod naszych stóp. Nasza ziemia już nigdy nie będzie taka sama. Zrób, co możesz by naprawić zniszczenia, które trzęsienie ziemi spowodowało twemu miastu i twoim ludziom." }
  { key: PHRASE_earthquake_reason_A, text:  	 	 					"z powodu okropnego trzęsienia ziemi," }
  { key: PHRASE_earthquake_reason_B, text:	  "w dodatku okropne trzęsienie ziemi," }
  { key: PHRASE_earthquake_reason_C, text:	  "pomimo wielkiego trzęsienia ziemi" }
  { key: PHRASE_earthquake_no_reason_A, text:  	 						"mieszkańcy są przerażeni, ponieważ" }
  { key: PHRASE_earthquake_no_reason_B, text:	  "kłopoty jeszcze raz nawiedziły miasto" }
  { key: PHRASE_earthquake_no_reason_C, text:	  "" }

  { key: PHRASE_stormy_seas_title, text: 					"Sztorm" }
  { key: PHRASE_stormy_seas_initial_announcement, text: 	"[greeting] [player_name], [reason_phrase] wzburzone wody zagroziły rozdarciem statków handlowych na strzępy. Mogą minąć miesiące zanim wiatry uspokoją się, a kupcy odważą się ponownie wyruszyć w drogę. Do tego czasu nie możemy handlować drogą morską." }
  { key: PHRASE_stormy_seas_reason_A, text:  	 	 					"z powodu niezgłębionych, gwałtownych sztormów," }
  { key: PHRASE_stormy_seas_reason_B, text:	  "podczas gdy spadła na nas plaga ostatnich sztormów," }
  { key: PHRASE_stormy_seas_reason_C, text:	  "mimo okropnych sztormów " }
  { key: PHRASE_stormy_seas_no_reason_A, text:  	 					"sztormy szaleją i" }
  { key: PHRASE_stormy_seas_no_reason_B, text:	  "nasze problemy dopiero się zaczęły, bowiem" }
  { key: PHRASE_stormy_seas_no_reason_C, text:	  "" }
                         
  { key: PHRASE_sandstorm_title, text: 						"Burza piaskowa" }
  { key: PHRASE_sandstorm_initial_announcement, text: 		"[greeting] [player_name], [reason_phrase] siekące piaski przysłoniły drogi, w niektórych miejscach całkowicie je pokrywając. Kupcy nie ryzykują zgubienia drogi w takich warunkach i nie ośmielają się wyruszyć. Dopóki wiatry nie osłabną, żaden kupiec nie będzie w stanie się przedostać." }
  { key: PHRASE_sandstorm_reason_A, text:  	 				"ponieważ kupcy nie ośmielą się wyruszyć podczas burzy piaskowej i handel lądowy wstrzymano," }
  { key: PHRASE_sandstorm_reason_B, text:	  "burze piaskowe wstrzymały kupców przed wyruszeniem w trasę. Również" }
  { key: PHRASE_sandstorm_reason_C, text:	  "mimo ostatnich burz piaskowych, które utrudniły handel," }
  { key: PHRASE_sandstorm_no_reason_A, text:  	 						"w związku z silnymi wiatrami," }
  { key: PHRASE_sandstorm_no_reason_B, text:	  "pustynia jest niebezpiecznym miejscem, bowiem" }
  { key: PHRASE_sandstorm_no_reason_C, text:	  "" }

  { key: PHRASE_wage_change_title_I, text: 					"Podwyżki w królestwie" }
  { key: PHRASE_wage_change_initial_announcement_I, text: 	"[greeting] [player_name], [reason_phrase] zarobki wzrosły w całym królestwie. Twoi pracownicy mogą wyjechać na zielone pastwiska jeśli nie będą opłacani tak dobrze jak mieszkańcy innych miast." }
  { key: PHRASE_wage_change_reason_I_A, text:  	 	 		"ponieważ zarobki wzrosły w całym królestwie," }
  { key: PHRASE_wage_change_reason_I_B, text:	  "zarobki wzrosły w całym królestwie, a" }
  { key: PHRASE_wage_change_reason_I_C, text:	  "mimo że zarobki wzrosły w całym królestwie," }
  { key: PHRASE_wage_change_no_reason_I_A, text:  	"czasy się zmieniają, a" }
  { key: PHRASE_wage_change_no_reason_I_B, text:	  "niektórzy się radują, a inni biadolą, bowiem" }
  { key: PHRASE_wage_change_no_reason_I_C, text:	  "" }
  { key: PHRASE_wage_change_title_D, text: 					"Spadek zarobków" }
  { key: PHRASE_wage_change_initial_announcement_D, text: 	"[greeting] [player_name], [reason_phrase] zarobki spadły w całym Egipcie. Wygląda na to, że wszędzie ludzie będą pracowali za mniej." }
  { key: PHRASE_wage_change_reason_D_A, text:  	 	 				"ponieważ zarobki spadły," }
  { key: PHRASE_wage_change_reason_D_B, text:	  "zarobki spadły, a co więcej," }
  { key: PHRASE_wage_change_reason_D_C, text:	  "mimo że zarobki spadły," }
  { key: PHRASE_wage_change_no_reason_D_A, text:  		"spróbuj zmniejszyć koszty," }
  { key: PHRASE_wage_change_no_reason_D_B, text:	  " niektórzy są zdenerwowani, ale nomarchowie cieszą się, bo" }
  { key: PHRASE_wage_change_no_reason_D_C, text:	  "" }

  { key: PHRASE_bad_water_title, text: 					"Skażenie wody" }
  { key: PHRASE_bad_water_initial_announcement, text: 	"[greeting] [player_name], [reason_phrase] część mieszkańców zachorowało, czego powodem może być woda pitna. Miejmy nadzieję, że problem się nie rozszerzy." }
  { key: PHRASE_bad_water_reason_A, text:  	 	 				"przez ostatnie zatrucie wody," }
  { key: PHRASE_bad_water_reason_B, text:	  "skażenie wody było wielkim nieszczęściem. Teraz" }
  { key: PHRASE_bad_water_reason_C, text:	  " mimo że woda była ostatnio zanieczyszczona," }
  { key: PHRASE_bad_water_no_reason_A, text:  		"pech nawiedza miasto, a" }
  { key: PHRASE_bad_water_no_reason_B, text:	  ", to rzeczywiście wielkie nieszczęście.  Wygląda na to, że" }
  { key: PHRASE_bad_water_no_reason_C, text:	  "" }

  { key: PHRASE_goldmine_cavein_title, text: 					"Zawał w kopalni złota" }
  { key: PHRASE_goldmine_cavein_initial_announcement, text: 	"[greeting] [player_name], [reason_phrase] kopalnia złota zawaliła się. Nasi architekci nie byli w stanie tego powstrzymać. Miejmy nadzieję, że pracownicy zdołali ujść z życiem, a złoto zostało wydobyte przed katastrofą." }
  { key: PHRASE_goldmine_cavein_reason_A, text:  	 	 			"ponieważ kopalnia złota zawaliła się," }
  { key: PHRASE_goldmine_cavein_reason_B, text:	  "ostatnie zawalenie się kopalni złota było wielce nieszczęśliwe. Teraz" }
  { key: PHRASE_goldmine_cavein_reason_C, text:	  "mimo że kopalnia złota ostatnio się zawaliła," }
  { key: PHRASE_goldmine_cavein_no_reason_A, text: 		"w związku z wędrującymi wydmami" }
  { key: PHRASE_goldmine_cavein_no_reason_B, text:	  "bez ostrzeżenia," }
  { key: PHRASE_goldmine_cavein_no_reason_C, text:	  "" }

  { key: PHRASE_landslide_title, text: 					"Osunięcie się ziemi" }
  { key: PHRASE_landslide_initial_announcement, text: 	"[greeting] [player_name], [reason_phrase] okropne osunięcie się ziemi przerwało szlak handlowy. Mogą minąć miesiące zanim droga zostanie oczyszczona, a kupcy znowu wyruszą w drogę." }
  { key: PHRASE_landslide_reason_A, text:  	 	 				"z powodu ostatniego osunięcia się ziemi," }
  { key: PHRASE_landslide_reason_B, text:	  "ostatnie osunięcie się ziemi było wyniszczające. Teraz," }
  { key: PHRASE_landslide_reason_C, text:	  "mimo że ostatnio miały miejsce okropne osunięcia się ziemi," }
  { key: PHRASE_landslide_no_reason_A, text:  	 					"Straszna wiadomość:" }
  { key: PHRASE_landslide_no_reason_B, text:	  "bez ostrzeżenia" }
  { key: PHRASE_landslide_no_reason_C, text:	  "" }

  { key: PHRASE_flood_fails_title, text: 					"Wylew prawdopodobnie zawiedzie" }
  { key: PHRASE_flood_fails_initial_announcement, text: 	"[greeting] [player_name], [reason_phrase] kapłani przynoszą złe wiadomości... obawiają się, że Nil nie wystąpi z brzegów! Sprawdzaj Nilometr regularnie... jeśli przewidywania kapłanów nie ulegną poprawie, lepiej żeby miasto było przygotowane na najgorsze." }
  { key: PHRASE_flood_fails_reason_A, text:  	 	 					"ponieważ oczekuje się, że Nil nie wyleje" }
  { key: PHRASE_flood_fails_reason_B, text:	  "oczekuje się, że Nil nie wyleje, a" }
  { key: PHRASE_flood_fails_reason_C, text:	  "mimo że oczekuje się, że Nil nie wyleje," }
  { key: PHRASE_flood_fails_no_reason_A, text:		"w związku z suszą w Afryce," }
  { key: PHRASE_flood_fails_no_reason_B, text:	  "nasze problemy dopiero się zaczęły, bowiem" }
  { key: PHRASE_flood_fails_no_reason_C, text:	  "" }

  { key : PHRASE_perfect_flood_title, text: 					"Oczekiwany idealny wylew" }
  { key : PHRASE_perfect_flood_initial_announcement, text: 	"[greeting] [player_name], [reason_phrase] to rzeczywiście błogosławieństwo, bowiem prawdopodobieństwo obfitego wylewu jest dość wysokie! Okresowo sprawdzaj Nilometr. Jeśli przewidywania się pogorszą, miasto może okazać się nieprzygotowane." }
  { key : PHRASE_perfect_flood_reason_A, text:  	 	 				"ponieważ oczekiwano, że wylew będzie obfity," }
  { key : PHRASE_perfect_flood_reason_B, text:	  "oczekiwano, że wylew będzie obfity, a" }
  { key : PHRASE_perfect_flood_reason_C, text:	  "mimo że oczekiwano, że wylew będzie obfity," }
  { key : PHRASE_perfect_flood_no_reason_A, text:  	 					"oczekiwane jest nadejście monsunów w Afryce, więc" }
  { key : PHRASE_perfect_flood_no_reason_B, text:	  "naprawdę mamy szczęście, bowiem" }
  { key : PHRASE_perfect_flood_no_reason_C, text:	  "" }

  { key: PHRASE_bedouin_attacks_you_title, text: 					"Armia beduińska atakuje" }
  { key: PHRASE_bedouin_attacks_you_initial_announcement, text:		"[greeting] [player_name], [reason_phrase] armia beduińska zbliża się do miasta i zaatakuje w ciągu [time_until_attack] miesięcy." }
  { key: PHRASE_bedouin_attacks_you_2year_reminder, text:			"[greeting] [player_name], [reason_phrase] armia beduińska porusza się coraz szybciej i dotrze do miasta za dwa lata.    " }
  { key: PHRASE_bedouin_attacks_you_1year_reminder, text:			"[greeting] [player_name], [reason_phrase] armia beduińska jest już w drodze i dotrze do miasta za rok." }
  { key: PHRASE_bedouin_attacks_you_6month_warning, text:			"[greeting] [player_name], [reason_phrase] armia beduińska jest przygotowana na wojnę i dotrze do miasta za sześć miesięcy. " }
  { key: PHRASE_bedouin_attacks_you_1month_warning, text:			"[greeting] [player_name], [reason_phrase] armia beduińska jest bardzo blisko i dotrze do miasta za miesiąc." }
  { key: PHRASE_bedouin_attacks_you_city_attacked_alert, text:  	"[greeting] [player_name], armia beduińska nadciąga!" }
  { key: PHRASE_bedouin_attacks_you_reason_A, text:  	 	 		"ponieważ twoje miasto szczęśliwie odparło armię beduińską," }
  { key: PHRASE_bedouin_attacks_you_reason_B, text:	  				"twoje miasto szczęśliwie odparło armię beduińską. Co więcej," }
  { key: PHRASE_bedouin_attacks_you_reason_C, text:	  "mimo że twoje miasto szczęśliwie odparło armię beduińską," }
  { key: PHRASE_bedouin_attacks_you_no_reason_A, text:  	"nieprzyjaciele pragną łupów, dlatego" }
  { key: PHRASE_bedouin_attacks_you_no_reason_B, text:	  "nasze kłopoty są wielkie, bowiem" }
  { key: PHRASE_bedouin_attacks_you_no_reason_C, text:	  "" }

  { key: PHRASE_gift_title_P, text: 				"Podarunek od Faraona" }
  { key: PHRASE_gift_title_C, text: 				"Podarunek od sąsiada" }
  { key: PHRASE_gift_granted_P, text:				"[greeting] [player_name], [reason_phrase] Faraon zarządził byś otrzymał podarunek w postaci [amount] [item] od [city_name]." }
  { key: PHRASE_gift_granted_C, text:				"[greeting] [player_name], [reason_phrase] miasto [city_name] pragnie przyznać ci podarunek w postaci [amount] [item]." }
  { key: PHRASE_gift_cash_granted_P, text:			"[greeting] [player_name], [reason_phrase] Faraon zarządził, byś otrzymał podarunek w wysokości [amount] debens od [city_name]." }
  { key: PHRASE_gift_cash_granted_C, text:			"[greeting] [player_name], [reason_phrase] miasto [city_name] pragnie przyznać ci podarunek w wysokości [amount] debens." }
  { key: PHRASE_gift_partial_space_P, text:			"[greeting] [player_name], [reason_phrase] Faraon zarządził, byś otrzymał podarunek w postaci [amount] [item] od [city_name].  Obecnie nie masz wystarczająco wolnego miejsca w magazynach lub w spichlerzach by pomieścić ten podarunek, ale możesz wcisnąć przynajmniej jego połowę." }
  { key: PHRASE_gift_partial_space_C, text:			"[greeting] [player_name], [reason_phrase] miasto [city_name] pragnie podarować ci [amount] [item].  Obecnie nie masz wystarczająco wolnego miejsca w magazynach lub spichlerzach by pomieścić ten podarunek, ale możesz wcisnąć przynajmniej jego połowę." }
  { key: PHRASE_gift_insufficient_space_P, text: 	"[greeting] [player_name], [reason_phrase] Faraon zarządził, byś otrzymał [amount] [item] od [city_name], ale w twoich magazynach i spichlerzach nie ma wystarczająco dużego miejsca. Zrób trochę miejsca, a podarunek zostanie ci dostarczony w następnym miesiącu." }
  { key: PHRASE_gift_insufficient_space_C, text: 	"[greeting] [player_name], [reason_phrase] miasto [city_name] pragnie podarować ci [amount] [item], ale w twoich magazynach i spichlerzach nie ma wystarczająco dużego miejsca. Zrób trochę miejsca, a podarunek zostanie ci dostarczony w następnym miesiącu." }
  { key: PHRASE_gift_last_chance_P, text: 			"[greeting] [player_name], z rozkazu Faraona, miasto [city_name] chciało podarować ci [amount] [item], ale nadal nie masz wystarczającej przestrzeni w swoich magazynach lub spichlerzach do jego zgromadzenia. Kazałeś czekać jego wysłannikom zbyt długo i stali się zniecierpliwieni. Przyjmij teraz ten częściowy podarunek, bowiem oni nie powrócą już więcej."  }
  { key: PHRASE_gift_last_chance_C, text: 			"[greeting] [player_name], miasto [city_name] chciało podarować ci [amount] [item], ale nadal nie masz wolnego miejsca w magazynach lub spichlerzach. Kazałeś czekać wysłannikom zbyt długo i stali się zniecierpliwieni. Przyjmij teraz ten częściowy podarunek, bowiem oni nie powrócą już więcej." }
  { key: PHRASE_gift_forfeited_P, text: 			"[greeting] [player_name], nadal nie masz wystarczającej przestrzeni by otrzymać [amount] [item] od [city_name], tak więc podarunek przepadł." }
  { key: PHRASE_gift_forfeited_C, text: 			"[greeting] [player_name], nadal nie ma miejsca byś mógł odebrać [amount] [item] od [city_name], tak więc podarunek przepadł." }
  { key: PHRASE_gift_accepted_P, text: 				"Z rozkazu Faraona, magazyny i spichlerze twego miasta zostały napełnione taką ilością [item] od [city_name] jaką mogły pomieścić." }
  { key: PHRASE_gift_accepted_C, text: 				"Magazyny i spichlerze twego miasta zostały napełnione taką ilością [item] od [city_name] jaką mogły pomieścić." }
  { key: PHRASE_gift_cash_accepted_P, text: 		"z rozkazu Faraona, [amount_granted] debens zostało dodane do twego skarbca." }
  { key: PHRASE_gift_cash_accepted_C, text: 		"Dzięki [city_name], [amount_granted] debens zostało dodane do twego skarbca." }
  { key: PHRASE_gift_postponed_P, text:				"Wysłannicy z [city_name] powrócą za miesiąc z dostawą [item]." }
  { key: PHRASE_gift_postponed_C, text: 			"Wysłannicy z [city_name] powrócą za miesiąc z dostawą [item]." }
  { key: PHRASE_gift_refused_P, text: 				"Chociaż odmówiłeś tego podarunku [item] od [city_name], jestem pewien, że komuś innemu przydałaby się nasza pomoc." }
  { key: PHRASE_gift_refused_C, text: 				"Chociaż odmówiłeś tego podarunku [item] od [city_name], jestem pewien, że komuś innemu przydałaby się nasza pomoc." }
  { key: PHRASE_gift_accepted_reason_P_A, text:  	 		"ponieważ przyjąłeś [amount] [item] od [city_name]" }
  { key: PHRASE_gift_accepted_reason_P_B, text:	  "w ślad za twoim ostatnim prezentem od [city_name]," }
  { key: PHRASE_gift_accepted_reason_P_C, text:	  "mimo ze przyjąłeś [amount] [item] od [city_name]," }
  { key: PHRASE_gift_accepted_reason_C_A, text:  	 		"ponieważ przyjąłeś [amount] [item] od [city_name]" }
  { key: PHRASE_gift_accepted_reason_C_B, text:	  "w ślad za twoim ostatnim prezentem od [city_name]," }
  { key: PHRASE_gift_accepted_reason_C_C, text:	  "mimo ze przyjąłeś [amount] [item] od [city_name]," }
  { key: PHRASE_gift_forfeited_reason_P_A, text:  	 		"ponieważ nie przyjąłeś [amount] [item] od [city_name]" }
  { key: PHRASE_gift_forfeited_reason_P_B, text:	  "nie przyjąłeś [amount] [item] od [city_name]. Również," }
  { key: PHRASE_gift_forfeited_reason_P_C, text:	  "chociaż nie przyjąłeś [amount] [item] od [city_name]." }
  { key: PHRASE_gift_forfeited_reason_C_A, text:  	 		"ponieważ nie przyjąłeś [amount] [item] od [city_name]." }
  { key: PHRASE_gift_forfeited_reason_C_B, text:	  "nie przyjąłeś [amount] [item] od [city_name]. Również," }
  { key: PHRASE_gift_forfeited_reason_C_C, text:	  "mimo że nie przyjąłeś [amount] [item] od [city_name]." }
  { key: PHRASE_gift_refused_reason_P_A, text:  	 		"ponieważ odmówiłeś [amount] [item] od [city_name]" }
  { key: PHRASE_gift_refused_reason_P_B, text:	  "odmówiłeś [amount] [item] od [city_name]. Teraz," }
  { key: PHRASE_gift_refused_reason_P_C, text:	  "chociaż odmówiłeś [amount] [item] od [city_name]," }
  { key: PHRASE_gift_refused_reason_C_A, text:  	 		"ponieważ odmówiłeś [amount] [item] od [city_name]" }
  { key: PHRASE_gift_refused_reason_C_B, text:	  "odmówiłeś [amount] [item] od [city_name]. Teraz," }
  { key: PHRASE_gift_refused_reason_C_C, text:	  "chociaż odmówiłeś [amount] [item] od [city_name]," }
  { key: PHRASE_gift_no_reason_P_A, text:  					"ponieważ przydałaby ci się pomoc" }
  { key: PHRASE_gift_no_reason_P_B, text:	  "ponieważ życzliwość Faraona nie zna granic," }
  { key: PHRASE_gift_no_reason_P_C, text:	  "poświęcenie twego miasta w boju zostało wielce docenione przez Faraona. W rezultacie" }
  { key: PHRASE_gift_no_reason_C_A, text:  					"ponieważ przydałaby ci się pomoc" }
  { key: PHRASE_gift_no_reason_C_B, text:	  "ponieważ Egipcjanie zawsze pomagają swym rodakom," }
  { key: PHRASE_gift_no_reason_C_C, text:	  "poświęcenie twego miasta w boju zostało wielce docenione przez lud Egiptu. W rezultacie" }

  { key: PHRASE_pharaoh_attacks_you_disembarked_alert, text:  		"[greeting] [player_name], [reason_phrase] armia Faraona przybyła by siłą domagać się twego miasta." }
  { key: PHRASE_eg_city_attacks_you_disembarked_alert, text:  		"[greeting] [player_name], [reason_phrase] armia egipska właśnie przybyła i atakuje miasto w tej chwili!" }
  { key: PHRASE_foreign_army_attacks_you_disembarked_alert, text:  	"[greeting] [player_name], [reason_phrase] [a_foreign_army] wylądowała i szturmuje miasto! Niech Seth nas wybawi." }
  { key: PHRASE_bedouin_attacks_you_disembarked_alert, text:  		"[greeting] [player_name], [reason_phrase] siły wrogiej beduińskiej armii wylądowały na naszych brzegach!" }

  { key: PHRASE_pyramid_congratulations_title, text:			"Piramida ukończona!" }
  { key: PHRASE_pyramid_congratulations, text:					"[greeting] [player_name], to spektakularne osiągnięcie! Po niezliczonych miesiącach pracy piramida została ostatecznie ukończona!" }
  { key: PHRASE_stepped_pyramid_congratulations_title, text:	"Schodkowa Piramida ukończona!" }
  { key: PHRASE_stepped_pyramid_congratulations, text:			"[greeting] [player_name], nareszcie Stopniowa Piramida została ukończona! Ten monument będzie stał wiecznie jako świadectwo twoich umiejętności." }
  { key: PHRASE_bent_pyramid_congratulations_title, text:		"Pochyła Piramida ukończona!" }
  { key: PHRASE_bent_pyramid_congratulations, text:				"[greeting] [player_name], budowa Pochyłej Piramidy została ostatecznie ukończona! To wielkie osiągnięcie dla twego miasta." }
  { key: PHRASE_mudbrick_pyramid_congratulations_title, text:	"Ceglana Piramida ukończona!" }
  { key: PHRASE_mudbrick_pyramid_congratulations, text:			"[greeting] [player_name], kamieniarze ukończyli rzeźbienie błyszczącej zewnętrznej obudowy klasowego wapienia i ceglana piramida jest ostatecznie ukończona!" }
  { key: PHRASE_mastaba_congratulations_title, text:			"Mastaba ukończona!" }
  { key: PHRASE_mastaba_congratulations, text:					"[greeting] [player_name], ostatnia cegła została ułożona na miejscu i praca nad Mastabą jest teraz ukończona!" }
  { key: PHRASE_sphinx_congratulations_title, text:				"Sfinks ukończony!" }
  { key: PHRASE_sphinx_congratulations, text:					"[greeting] [player_name], wreszcie kamieniarze ukończyli rzeźbienie potężnego Sfinksa. Ten monument będzie pilnował Egiptu przez całe wieki." }
  { key: PHRASE_obelisk_congratulations_title, text:			"Obelisk ukończony!" }
  { key: PHRASE_obelisk_congratulations, text:					"[greeting] [player_name], kamieniarze dokonali prac wykończeniowych na obelisku, który przetrwa wiele egipskich dynastii." }
  { key: PHRASE_sun_temple_congratulations_title, text:			"Świątynia słońca ukończona!" }
  { key: PHRASE_sun_temple_congratulations, text:				"[greeting] [player_name], po wielu miesiącach trudu, praca nad Świątynią Słońca ostatecznie dobiegła końca. To wielkie osiągnięcie dla twego miasta!" }
  { key: PHRASE_alex_library_congratulations_title, text:		"Biblioteka Aleksandryjska ukończona!" }
  { key: PHRASE_alex_library_congratulations, text:				"[greeting] [player_name], po wielu trudach drzwi Wielkiej Biblioteki zostały szeroko otwarte dla uczonych i erudytów na całym świecie." }
  { key: PHRASE_abu_simbel_congratulations_title, text:			"Abu Simbel ukończona!" }
  { key: PHRASE_abu_simbel_congratulations, text:				"[greeting] [player_name], to wspaniałe i spektakularne osiągnięcie! Twoi wykwalifikowani robotnicy ukończyli wieczny monument, który obdarzy sławą imię faraona w całym Egipcie." }
  { key: PHRASE_caesareum_congratulations_title, text:			"Cezareum ukończone!" }
  { key: PHRASE_caesareum_congratulations, text:				"[greeting] [player_name], wspaniała świątynia i olśniewający dziedziniec Cezareum został ukończony. Żadne słowa nie opiszą jego piękna i przepychu." }
  { key: PHRASE_lighthouse_congratulations_title, text:			"Latarnia morska na Faros ukończona!" }
  { key: PHRASE_lighthouse_congratulations, text:    "[greeting] [player_name], po wielu kadziach wylanego potu w ciężkiej pracy, robotnicy uważnie ustawili ostatni blok marmuru wspaniałej latarni morskiej z wyspy Faros. Teraz jej snop światła przyciągnie kupców z całego świata." }
  { key: PHRASE_mausoleum_congratulations_title, text:			"Mauzoleum ukończone!" }
  { key: PHRASE_mausoleum_congratulations, text:				"[greeting] [player_name], święte Mauzoleum ostatecznie zostało ukończone! To niezwykłe osiągnięcie dla twego miasta." }
  { key: PHRASE_smalltomb_congratulations_title, text:			"Mały Grobowiec ukończony!" }
  { key: PHRASE_smalltomb_congratulations, text:				"[greeting] [player_name], Budowa Małego Grobowca dobiegła końca. To niezwykłe osiągnięcie dla twego miasta." }
  { key: PHRASE_medtomb_congratulations_title, text:			"Średni Grobowiec ukończony!" }
  { key: PHRASE_medtomb_congratulations, text:				"[greeting] [player_name], po długim czasie budowa Średniego Grobowca dobiegła końca. Nasz faraon nie musi się już obawiać podróży w zaświaty." }
  { key: PHRASE_largetomb_congratulations_title, text:			"Duży Grobowiec ukończony!" }
  { key: PHRASE_largetomb_congratulations, text:				"[greeting] [player_name], po wielu latach ciężkiej pracy, Twoi robotnicy ukończyli ważną budowlę na czas! To naprawdę wielkie osiągnięcie." }
  { key: PHRASE_grandtomb_congratulations_title, text:			"Wielki Grobowiec ukończony!" }
  { key: PHRASE_grandtomb_congratulations, text:				"[greeting] [player_name], po wyczerpującej i żmudnej pracy Wielki Grobowiec został ukończony i chwali imię Egiptu w całym świecie. Wspaniała budowla przyczyni się do świętej podróży w zaświaty naszych władców." }

  { key: PHRASE_troopcarryover_title, text:   "Lojalni żołnierze dołączyli do Ciebie" }
  { key: PHRASE_troopcarryover_initial_announcement, text: "Twoi najlepsi żołnierze uczestniczący w ostatniej misji pragną dołączyć do Ciebie. Wybuduj [reason_phrase] dla tych wojowników, a oni powrócą." }
  { key: PHRASE_troopcarryover_inf_only, text: "fort piechoty" }
  { key: PHRASE_troopcarryover_arch_only, text: "fort łuczników" }
  { key: PHRASE_troopcarryover_char_only, text: "fort z rydwanami" }
  { key: PHRASE_troopcarryover_inf_arch, text: "forty piechoty i łuczników" }
  { key: PHRASE_troopcarryover_inf_char, text: "fort piechoty i fort z rydwanami" }
  { key: PHRASE_troopcarryover_arch_char, text: "fort łuczników i fort z rydwanami" }
  { key: PHRASE_troopcarryover_all_three, text: "fort piechoty, łuczników i fort z rydwanami" }
  { key: PHRASE_pyramid_speedup_title, text: "Boska pomoc" }
  { key: PHRASE_pyramid_speedup_announcement, text: "[reason_phrase] raduje się z powodu Twego oddania i pragnie przyspieszyć prace nad monumentem. Oto nadszedł czas błogosławieństwa, którego [reason_phrase] udziela Twoim robotnikom." }
  { key: PHRASE_pyramid_minor_speedup_announcement, text: "[reason_phrase] dostrzega Twój wielki szacunek i odwzajemnia go swoją pomocą przy budowie monumentu. Nadszedł czas, aby robotnicy odpoczęli, gdyż [reason_phrase] zadba o dostarczenie niezbędnych materiałów." }
  { key: PHRASE_pyramid_speedup_Osiris, text: "Ozyrys" }
  { key: PHRASE_pyramid_speedup_Ra, text: "Ra" }
  { key: PHRASE_pyramid_speedup_Ptah, text: "Ptah" }
  { key: PHRASE_pyramid_speedup_Seth, text: "Seth" }
  { key: PHRASE_pyramid_speedup_Bast, text: "Bastet" }
]