log_info("akhenaten: messages config started")

game_messages_po {
    message_potter_history {
        id: 1,

        size [30, 28]
        title { text: "Garncarz" }
        advisor: ADVISOR_TRADE
        content {
            text: "Garncarze potrzebują do pracy zapasu gliny. Niektóre miasta mogą same ją wydobywać, budując @92glinianki. Inne muszą sprowadzać glinę od partnera handlowego (więcej o handlu przeczytasz @47tutaj). @PDostawcy przynoszą garncarzom glinę z glinianek, jeśli miasto je ma, albo z @4magazynów. Garncarz przechowuje trochę zapasowej gliny na swoim podwórzu, dzięki czemu może jeszcze przez jakiś czas pracować, gdy dostawy z jakiegoś powodu zostaną przerwane. @PGarncarze potrzebują także dostępu do drogi i robotników w pobliżu. Pracują najwydajniej przy pełnej obsadzie, ale działają również wtedy, gdy brakuje im ludzi (choć z mniejszą wydajnością). Jeśli garncarz wytwarza naczynia, zobaczysz go pochłoniętego pracą. Dostawcy zatrudnieni przez garncarza zanoszą gotowe wyroby do magazynu lub do @473lampiarni (która potrzebuje zapasu wyrobów garncarskich i oliwy, by produkować lampy). @PWyroby garncarskie to w mieście ważny towar. @56Domy potrzebują ich, by rozwinąć się na wyższe poziomy, a zapas trzeba stale uzupełniać, aby domy nie podupadały. Popyt na naczynia nigdy nie ustaje: mieszkańcy wciąż wymieniają potłuczone lub zużyte sztuki. O tym, jak dostarczać gotowe towary mieszkańcom, przeczytasz w haśle o @2bazarach. @PWyroby garncarskie są też niezbędne przy budowie @478królewskich&grobowców. Gdy lampiarz napełni naczynie oliwą, powstaje mocna lampa oświetlająca drogę budowniczym grobowców.  @PWyroby garncarskie można także importować i eksportować. O otwieraniu szlaków handlowych przeczytasz w haśle o @47handlu. Jeśli twoje miasto handluje wyrobami garncarskimi, pamiętaj o potrzebach mieszkańców. Powiedz swojemu @24ministrowi&handlu, ile wyrobów garncarskich należy trzymać w magazynach na użytek mieszkańców, albo pozwól, by sam ustalił tę ilość.  @PLudzie nie chcą mieszkać zbyt blisko hałaśliwego, zakurzonego garncarza, dlatego garncarnia obniża urok okolicy. @L@LAby dowiedzieć się więcej o garncarstwie w starożytnym Egipcie, kliknij @198tutaj."
        }
    }

    message_bazaar_history {
        id: 2,

        size [30, 28]
        title { text: "Bazar" }
        content {
            text: "Bez bazarów ludzie nigdy nie będą mieli dostępu do żywności i towarów przechowywanych w @3spichlerzach i @4magazynach. Tylko bazary rozprowadzają potrzebne zapasy wśród ludności. @PAby działać jak należy, bazary potrzebują dostępu do drogi i pełnej obsady. Bazar z niepełną załogą nadal będzie działał, ale znacznie mniej wydajnie. @PKażdy bazar zatrudnia dwóch kupców: jeden kupuje żywność w spichlerzach, drugi nabywa towary z magazynów.  Każdy ma swoją specjalność: kupiec od spichlerza nie może brać towarów z magazynu i na odwrót.  Każdy z nich może jednak kupić naraz więcej niż jedną rzecz.  Na przykład kupiec, który idzie do spichlerza, może nabyć zboże i granaty. Nie może natomiast kupić zboża i wyrobów garncarskich, bo tych nigdy nie przechowuje się w spichlerzu.  @PGdy kupiec bazarowy znajdzie potrzebne towary, orszak pomocników niesie ładunek na bazar. @PKupiec bazarowy to @42„wędrowiec&z&celem”. Całe życie krąży między swoim bazarem a spichlerzami i magazynami miasta.  Jego obowiązki nie obejmują chodzenia po zapasy na drugi koniec miasta, a w swoim zasięgu nie będzie robić interesów z więcej niż trzema źródłami zaopatrzenia.  Jeśli przyłapiesz go na bezczynności, gdy jest robota, to pewnie oczekujesz, że będzie chodził zbyt daleko albo miał do czynienia ze zbyt wieloma dostawcami.  @PDrugi pracownik bazaru, handlarz bazarowy, bierze towary przyniesione przez kupców i rozprowadza je po pobliskich dzielnicach. Gdy przechodzi w odległości dwóch pól od domów, zaopatruje każdy z nich we wszystko, czego potrzeba, o ile ma to na stanie. Dowiaduje się też, jakich towarów pragną klienci, by ulepszyć swoje domy, i przekazuje te potrzeby kupcowi, żeby ten mógł zdobyć odpowiednie rzeczy. Najpierw uzupełnia się to, czego dom potrzebuje, by nie podupaść (zob. hasło @56domy&i&urok&okolicy). Gdy te potrzeby są zaspokojone, kupcy starają się zdobyć kolejną rzecz potrzebną domowi do rozwoju. @PHandlarz bazarowy jest więc „wędrowcem bez celu”. Ma chodzić po okolicznych kwartałach i obsługiwać klientów, a nie zmierzać do określonego miejsca. Jeśli jakaś grupa domów nie dostaje towarów, sprawdź, którędy chodzi handlarz. Nie trzyma się on ustalonej trasy. Na każdym skrzyżowaniu sam wybiera kierunek i nie zawsze idzie tą samą drogą. Starannie planuj ulice w mieście i używaj @358blokad&drogi, by utrzymać handlarzy bazarowych w ryzach. Bazar rozwinięty do wyższego poziomu (poznasz go po tym, że jeden z namiotów zastępuje mały budynek) wysyła dwóch „wędrowców bez celu” zamiast jednego.  @PZanim ludzie zapragną czegoś więcej, jak piwo czy płótno, trzeba zaspokoić ich potrzeby podstawowe, takie jak żywność i garnki. Kupcy bazarowi pominą magazyn pękający od płótna, jeśli obsługiwane przez nich domy domagają się wyrobów garncarskich. Dlatego bardzo ważne jest utrzymanie stałych dostaw towaru, odkąd domy zaczną go żądać. Pamiętaj, że rozwijające się domy zwykle mieszczą więcej ludzi, a więc zużywają więcej towarów. Czasem trzeba będzie dobudować kolejne bazary, by dzielnica była dobrze zaopatrzona. Kliknij dom prawym przyciskiem myszy, aby zobaczyć, czego jego mieszkańcy potrzebują w danej chwili.   @PAby mieszkańcy otrzymywali potrzebną żywność i towary, buduj spichlerze i magazyny w pobliżu bazarów.  Za pomocą specjalnych rozkazów dla spichlerzy i magazynów dopilnuj, by miały to, czego bazary potrzebują. @PJeśli chcesz mieć większą kontrolę nad bazarem, kliknij jego przycisk „Specjalne rozkazy”, aby zobaczyć listę wszystkich towarów, które może mieć na stanie. Kliknij towar, by określić, czy bazar ma go kupować. @PChoć mieszkańcy muszą żyć w pobliżu bazarów, by mieć dostęp do wszystkich upragnionych towarów, nikt nie chce mieszkać zbyt blisko nich. To hałaśliwe miejsca, nieraz pełne podejrzanych typów, i potrafią też cuchnąć.  @L@LAby poczuć widoki, dźwięki i zapachy starożytnego egipskiego bazaru, kliknij @199tutaj."
        }
    }

    message_building_granary {
        id: 3,

        size [30, 28]
        title { text: "Spichlerz" }
        content {
            text: "@PSpichlerze składują spożywaną przez mieszkańców żywność. @2Bazar i kupcy pobierają z niego żywność, aby rozprowadzać ją wśród ludności. @PSpichlerze muszą mieć dostęp do dróg i siły roboczej. Zaglądając do komór możesz sprawdzić ich zawartość. Kliknij prawym przyciskiem myszy na Spichlerz, aby zobaczyć dokładnie ile żywności magazynuje w komorach. @P@89Żywność&i&farmy, @84rybołóstwo i przystanie, @360farmy&hodowlane oraz @359myślistwo wymagają przewoźników, którzy przetransportują produkty do spichlerzy. Dobrze jest umieszczać spichlerze blisko producentów żywności. Jeśli zarówno odbiorcy, jak i producenci muszą czekać na pokonującego daleką drogę przewoźnika, produkcja zostanie spowolniona lub wstrzymana dopóki nie dotrze on na miejsce i nie odbierze produktów, które już leżą przygotowane na stosach.   @PJeśli wszystkie spichlerze są pełne, przewoźnicy nie będą czekać na zwolnienie się w nich miejsca, jeśli poinstruujesz @4magazyn, aby przyjął poszczególne produkty.   @PAby zarządzać przepływem żywności w mieście możesz wydać spichlerzowi specjalne rozkazy. Kliknij prawym przyciskiem myszy na spichlerz; następnie wybierz przycisk specjalne rozkazy, aby rozpocząć wydawanie dyspozycji. Wszystkie przedmioty, które spichlerz może przechowywać, są spisane. Kliknij na przedmiot, aby zmienić sposób w jaki poszczególny spichlerz traktuje żywność. Masz do wyboru: @L@LZaakceptuj wszystkie/uzupełnij spichlerz @LAby ustalić limit pojemności spichlerza użyj komendy uzupełnij. Możesz rozkazać uzupełnienie 1/4, 1/2 lub 3/4 spichlerza. Jeśli nie chcesz ustalać limitu na przyjęcie poszczególnych produktów, rozkaż mu przyjęcie wszystkiego. Przydatne jest rozkazanie składowania równych ilości żywności różnych rodzajów. @L@LNie akceptuj @LUżyj tej komendy, aby zatrzymać przyjmowanie żywności.   Spichlerz nie będzie przyjmował nowych dostaw, ale kupcy bazarowi i przewoźnicy z innych spichlerzy będą pobierać z niego towary aż do wyczerpania zapasów. Spraw, aby przewoźnicy częściej trafiali do bliższych spichlerzy oraz pilnuj aby żywność, którą chcesz eksportować nie została skonsumowana.   @L@LSzukaj @LJeśli spichlerz pustoszeje, użyj komendy 'szukaj'. Przewoźnik zaopatrujący spichlerz będzie szukał produktu w innych spichlerzach lub w innym mieście dopóki nie wykona zamówienia. Możesz rozkazać spichlerzowi, aby uzyskał 1/4, 1/2, 3/4 lub pełny zapas. Ta opcja pomoże najbardziej oddalonym spichlerzom pozostać dobrze wyposażonymi. @L@LOpróżnij spichlerz/żywność @LJeśli wydasz tą komendę, przewoźnicy ze spichlerza spróbują go opróżnić z żywności i znaleźć inny spichlerz lub magazyn, który przyjmie towary. Spichlerz, który ma zostać opróżniony nie przyjmie nowych dostaw żywności. Użyj tej komendy jeśli zdecydowałeś się zniszczyć spichlerz lub jeśli chcesz usunąć żywność, która się w nim znajduje. @L@PSpichlerze są pełne pyłu i gryzoni. Nie są przez to mile widzianym sąsiadem. @L@LKliknij @5tutaj, aby przeczytać o spichlerzach w starożytnym Egipcie."
        }
    }

    message_building_storage_yard {
        id: 4,

        size [30, 28]
        title { text: "Magazyn" }
        content {
            text: "@PMagazyny są miejscami składowania wszystkich gotowych towarów i nadwyżki surowców. Przechowają również żywność, jeśli każesz im tak się zachować (zobacz specjalne rozkazy poniżej). Pomagają też przekazywać importowane i eksportowane produkty (zobacz @47handel).   @PAby funkcjonować potrzebują dostępu do dróg i siły roboczej. Magazyny są najbardziej wydajne, gdy mają komplet pracowników. Są w stanie funkcjonować także bez tego kompletu pracowników, ale mogą zaprzestać wtedy przyjmowania poszczególnych towarów. @PKażdy magazyn jest podzielany na 8 działów i może przechowywać do ośmiu różnych produktów. Każdy dział może przyjąć tylko jeden typ produktów, ale ten sam produkt może być przechowywany w kilku działach. Ilość poszczególnych produkt, która może być przechowywana zależy od ich rozmiaru. Im większy produkt, tym mniejszą jego ilość może przechowywać magazyn. Na przykład jedna część magazynu może przechowywać dużo więcej wyrobów garncarskich niż bloków kamienia.   @PWiele innych budynków potrzebuje łatwego dostępu to magazynów. Przemysł dostarcza produkty do pobliskich magazynów, a kupcy bazarowi podążają do nich po towary potrzebne ich klientom. Magazyny z kolei dostarczają surowce i inne potrzebne towary do pobliskich budynków. Przewoźnicy z magazynów będą niechętnie podróżować na długie odległości jeśli zajdzie taka potrzeba, ale przemysł może stanąć podczas oczekiwania na dostawy. Mądrze jest umieścić magazyny blisko wszystkich ważnych obiektów, które ich potrzebują. @PKliknij prawym przyciskiem myszy na magazyn, aby dowiedzieć się ile dokładnie każdego przedmiotu poszczególny magazyn posiada i czy może pomieścić więcej towarów. Jeśli nie może przechować więcej poszczególnych przedmiotów, jest on wyświetlany na żółto. @PMożesz kontrolować napływ i odpływ towarów poprzez specjalne rozkazy. Gdy klikniesz na temat specjalne rozkazy, a panel pokazujący wszystkie towary jest obecnie dostępny, to zostanie on wyświetlony. Niekiedy, będziesz miał dostęp do wszystkich towarów. Użyj klawiszy 'Przewijaj' na górze ekranu, aby zobaczyć więcej dostępnych towarów. @PKliknij na produkt, aby wydać magazynowi dyspozycje co do tego, jak ma się obchodzić się z towarem. Te rozkazy to: @L@LZaakceptuj wszystkie/uzupełnij @LAby ustalić limit magazynowania poszczególnych  produktów użyj komendy uzupełnij. Możesz kazać magazynowi uzupełnić 1/4, 1/2 lub 3/4 jego objętości. Jeśli nie chcesz ustalać limitu na poszczególne produkty każ mu, aby przyjął wszystko. Ten wybór jest przydatny, gdy chcesz, aby magazyn przechowywał równe ilości towarów lub jeśli chcesz przechowywać żywność na eksport.   @L@LNie Akceptuj @LUżyj tej komendy, aby zakazać magazynowi przyjmowania towarów. Magazyn nie przyjmie nowych dostaw poszczególnych produktów, ale kupcy, partnerzy handlowi i przemysł w mieście mogą brać towary, które magazyn wciąż posiada dopóki ich zapas nie zostanie całkowicie wyczerpany. Użyj tej opcji, aby przewoźnicy omijali bliższe magazyny, a wybierali bardziej oddalone. Jeśli nie określisz tego, magazyn nie przyjmie żywności i trafi ona do spichlerzy.  @L@LSzukaj @LJeśli magazyn wyczerpie zapasy, użyj komendy szukaj. Przewoźnik będzie szukał przedmiotu w innym magazynie dopóki go nie znajdzie. Możesz kazać magazynowi, aby zapełnił się w 1/4, 1/2, 3/4 lub w pełni. Ta opcja może pomóc w określeniu, które magazyny mają zostać zapełnione. @L@LOpróżnij @LJeśli wydasz tą komendę, przewoźnik będzie próbował opróżnić magazyn z poszczególnych przedmiotów, mając nadzieję , że przemysł lub inne magazyny przyjmą go. Użyj tej komendy jeśli zdecydowałeś się zniszczyć magazyn lub chcesz usunąć towary, które przechowuje. @L@PMagazyny są kluczem do uzyskania towarów dla miasta i jego mieszkańców. @2Bazary otrzymują towary bezpośrednio z magazynu. Magazyny są również ważne dla handlu. Wszystkie importowane towary są w nich przechowywane. Również wszystkie towary przeznaczane na eksport są tam trzymane dopóki handlarze z innych miast nie przyjdą ich odebrać. @L@LWięcej o starożytnych egipskich magazynach dowiesz się klikając @6tutaj."
        }
    }

    message_granary_history_2 {
        id: 5

        size [30, 20]
        title { text: "Spichlerz" }
        content {
            text: "@PPonieważ podczas wylewów uprawa roli była niemożliwa, konieczna była budowa spichlerzy, aby przez cały rok zapewnić żywność dla mieszkańców Egiptu. Spichlerze nie tylko przechowywały zboże i inną żywność, ale również produkowały mąkę.  @L@LWygląd spichlerza ewoluował w ciągu wieków. W okresie archaicznym wyglądał jak laska z czubkiem w kształcie kopuły. Wykonany był z drewna lub cegły, ze schodami wiodącymi do luków. W Średnim Państwie spichlerz wyglądał jak czworobok z płaskim dachem, jak te pokazane w grze. Trzeci typ spichlerzy był używany tylko podczas zbiorów. Miały one specyficzny, trapezoidalny kształt. Nadawały się do przechowywania żywności. @L@LWiększość spichlerzy była ściśle nadzorowana przez władze. Karmiły one bowiem żołnierzy, budowniczych i innych robotników nie pracujących na roli. Niektórzy bogatsi mieszkańcy, a nawet bogatsi rolnicy, mieli własne spichlerze do przechowywania części zbiorów."
        }
    }

    message_storage_yard_history {
        id: 6

        size [30, 20]
        image { id: 79, pos [15, 15] }
        title { text: "Magazyn", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Umieszczane blisko Nilu i głównych szlaków handlowych magazyny przechowywały nadwyżkę produkcji i przedmioty przeznaczane na handel. Ponieważ padało mało deszczy, wiele magazynów w starożytnym Egipcie było odkrytych. Nadzorowali je pisarze, którzy prowadzili ścisły spis zapasów."
        }
    }

    message_keyboard_commands {
        id: 7

        size [30, 28]
        title { text: "Komendy z klawiatury" }
        subtitle { text: "Klawisze kontrolne" }
        content {
            text: " Komendy mogą być wydawane przez klawiaturę. Te komendy to: @LKey       Efekt @L@LA       Rozkaz: wybrane statki atakują @Pwszystkich wrogów. @L@LC       Pokazuje Ryzyko: Przestępczość @Plub rokazuje wybranemu oddziałowi jazdy @Pprzystąpić do szarży. @L@LD       Pokazuje Ryzyko: Zawalenie się. @L@LE       Rozkazuje wybranemu okrętowi @Ptransportowemu by unikał wrogów. @L@LF       Pokazuje Ryzyko: Ogień lub @Prozkazuje wybranej kompanii powrócić do @Pfortu. @L@LH       Rozkazuje wybranemu okrętowi @Pzachowanie pozycji. @L@LL       Pokazuje za każdym razem inną @Pkompanię. @L@P        Jeśli kompania jest wybrana, 'L' @Pwydaje rozkaz 'zachować teren w luźnej @Pformacji'. @L@LH       Ukrywa urwiska. @L@LM       Gdy wybierasz monument z listy @Pbudynków, jego obraz przyczepia się do @Pkursora i pokazuje ile miejsca ten obiekt @Pzajmie. Trzymając klawisz 'M' odciskasz @Pobraz obiektu w jednym miejscu i możesz @Pzmienić widok miasta bez zmiany @Pplanowanego umiejscowienia budowli. @PPuszczając klawisz 'M' przechodzisz do @Pnormalnego zachowania myszy lub klikając, @Pumieszczasz obiekt w wybranym miejscu.   @L@P        Wciśnij 'M' gdy  formacja wojskowa @Pjest wybrana, a wydasz rozkaz do zmiecienia @Pnieprzyjaciela w pył. @L@LN       Rozkazuje  wybranej kompanii lub @Pokrętowi zaatakowanie najbliższego wroga. @L@LP       Zatrzymuje upływ czasu w grze. Nie @Pmożesz w tym czasie budować. @L@LR       Przy umieszczaniu monumentu, @Pbramy lub kompleksu świątyń, 'R' obraca część @Pstruktury zgodnie z ruchem wskazówek zegara. @PPosągi wyświetlą wiele stylów.   @L@P        Wybranej jednostce wojskowej 'R' @Prozkazuje zmianę orientacji (obrót). 'R' @Prozkazuje również wybranym okrętom transportowym @Plub wojennym powrócić do stoczni na naprawy. @L@LT       Pokazuje Ryzyko: Problemy.   @L@P        Wybranej jednostce wojskowej, 'T' @Pwydaje rozkaz 'utrzymać teren w zwartej @Pformacji'. @L@LW       Pokazuje Nakładkę : Woda. @L@P        Wybranemu okrętowi lub transportowi, @P'W' rozkazuje powrócić do przystani. @L@LX       Pokazuje zasięg opodatkowania @L@LY       Pokazuje ryzyko: zasięg malarii @L@LZ       Pokazuje ryzyko: zasięg choroby @L@LSpace   Wciśnij spację, aby wybrać pomiędzy @Lostatnio wybraną nakładką i normalnym widokiem @Pmiasta. @L@LEsc     (escape) Wyjście z gry. @L@L[       (otwarty nawias) redukuje prędkość @Pgry o 10 procent. @L@L]       (zamknięty nawias) zwiększa prędkość @Pgry o 10 procent. @L@L`       (apostrof) Minister zatrudnienia @L@L1       Minister wojny @L@L2       Doradca polityczny @L@L3       Nadzorca wskaźników @L@L4       Minister handlu @L@L5       Minister żywności @L@L6       Minister zdrowia @L@L7       Minister edukacji @L@L8       Minister rozrywki @L@L9       Minister wierzeń @L@L0       Minister finansów @L@L-       (znak minus) Premier @L@L=       (znak równości) Minister monumentów @L@LCTRL+F1 @PTworzy w aktualnym położeniu nakładkę F1 @L@LCTRL+F2 @PTworzy w aktualnym położeniu nakładkę F2 @L@LCTRL+F3 @PTworzy w aktualnym położeniu nakładkę F3 @L@LF1      Przeskakuje do nakładki F1  @L@LF2      Przeskakuje do nakładki F2  @L@LF3      Przeskakuje do nakładki F3  @L@LF6      Przełącza na widok w oknach @L@LF7      Ustaw rozdzielczość na 640x480 @L@LF8      Ustaw rozdzielczość na 800x600 @L@LF9      Ustaw rozdzielczość na 1024x768"
        }
    }

    message_work_camp_history {
        id: 8
        
        size [30, 28]
        title { text: "Obóz pracy" }
        content {
            text: "Chłopi zbierają się w obozach pracy, aby uzyskać przydział do pracy na @45terenach&zalewowych lub przy @370monumencie. Podczas sezonu upraw większość rolników jest przypisana do pracy na roli. Podczas wylewu wszyscy pracują przy budową miasta. Jeżeli nie budujesz aktualnie żadnych monumentów robotnicy będą podczas wylewu najwyżej grać w senet w karczmach. Jeśli miasto posiada za mało obozów pracy w stosunku do farm na terenach wylewowych, zauważysz specyficzny rytm ustalany przez wylewy. @PObozy Pracy potrzebują dostępu do dróg i muszą mieć swą własną załogę. Najlepiej jest umieścić obozy pracy blisko farmy i budowy, aby wieśniacy nie musieli iść zbyt daleko. Jest ustalona pewna maksymalna odległość, którą mogą pokonać robotnicy. Im więcej obozów pracy miasto posiada, tym szybciej może budować, ponieważ więcej robotników będzie dostępnych podczas sezonu upraw. @PLiczba farm przypadająca na jeden obóz pracy zależy od odległości. Obóz pracy z pełną załogą dostarcza jednego robotnika każdego tygodnia (4 na miesiąc). Robotnik wyrusza na najbliższą farmę potrzebującą rąk do pracy, gdzie będzie pracował przez 6 miesięcy. @PKiedy farma nie została w pełni wykorzystana po upływie okresu pracy robotnika, obóz pracy odnotuje, że farma potrzebuje innego chłopa, jeśli uprawa ma być kontynuowana bez przeszkód - pamiętaj, że sezon w większości regionów trwa dziewięć miesięcy. Jeśli używasz jednego obozu pracy, który ma dostarczyć siłę roboczą na wiele farm, niektóre z nich mogą w ogóle nie otrzymać robotników lub mieć kłopoty z ciągłą obsadą. @PMożesz stworzyć wiele farm na terenach zalewowych z tylko jednym lub dwoma obozami pracy, ale wiele z pól nie wykorzysta swego potencjału, a robotnicy będą pracować przy monumencie tylko podczas wylewu. @PNa dobrą sprawę jeden obóz może dostarczyć robotników na cztery do sześciu najbliższych upraw bez przerw i zachowuje kilku chłopów na pracę w mieście. Budując więcej obozów zwiększysz szybkość budowania monumentów. @L@LWięcej na temat życia w starożytnym Egipcie dowiesz się klikając @155tutaj."
        }
    }

    message_frequently_asked_questions {
        id: 9
        
        size [30, 28]
        title { text: "Częste Problemy" }
        content {
            text: "Pieniądze @PP: Chcę, żeby miasto miało pieniądze. Jak najlepiej zapełnić skrzynie skarbca? @PO: Najlpiej, jeśli miasto więcej zarobi niż straci. @PUpewnij się, że wszyscy mieszkańcy płacą podatki. Zwiększenie stopy podatkowej spowoduje większe zyski, ale może obniżyć urok miasta. Otwórz także @47szlaki&handlowe tak szybko jak to możliwe i eksportuj tak dużo jak możesz (sprawdź na @32mapie&świata jak wiele inne miasta mogą przyjąć towaru). @PZmniejszenie wydatków także zwiększa dochód. Buduj miasto powoli i ostrożnie. Postawienie budynku kosztuje, ale musisz zapłacić także robotnikom. Zbyt szybkie rozbudowywanie miast może łatwo wpuścić cię w długi. @L@PP: Dlaczego nie mogę zebrać podatków? @PO:Upewnij się, że zbudowałeś pałac. Miasto nie może zebrać podatków dopóki nie powstanie pałac. @L@PP: Ciężko pracuję, a nie zapłacono mi. Co się dzieje? @PO: W Faraonie nie możesz otrzymać zapłaty dopóki nie zbudujesz rezydencji.  @L@PP: Jak mam płacić daninę. Co się stanie jak tego nie zrobię? @PO: Daninę płacisz automatycznie pod koniec roku, zakładając że masz pieniądze. Kiedy zbliża się koniec roku upewnij się, że w skarbcu leży kilka debenów. Jeśli nie, nie będziesz mógł zapłacić, przez co spadnie @35wskaźnik&królestwa. Jeśli nie zapłacisz drugi raz z rzędu, wskaźnik obniży się o trochę więcej, a każde kolejne 12 miesięcy zwiększy karę. Poczytaj o @48długach. @L@LWędrowcy @L@PP: Dlaczego w niektórych budowlach jest napisane, że nie ma dostępu do pracowników? @PO: Prawdopodobnie zbudowałeś @358blokadę&drogi za blisko budynku. Obserwuj przez chwilę budowlę by sprawdzić, z której strony blokady chodzą ludzie. Czasami budynki wysyłają pracowników w złym kierunku. Zbuduj blokadę trochę dalej. @L@LReligia @PP: Chciałbym zorganizować festiwal, ale nie mogę. Dlaczego? @PO: Jest wiele powodów. Najpierw musisz upewnić się, że dysponujesz w mieście placem festiwalowym. Festiwal może odbywać się jedynie na placu. A może były już dwa festiwale w tym roku? Miasto ogranicza się do takiej właśnie liczby. Jeśli organizujesz wielki festiwal, to upewnij się, że masz dość piwa na tę okoliczność. Wreszcie sprawdź skarbiec miasta. Jeśli nie masz dość pieniędzy na festiwal, nie będziesz mógł go zorganizować. @L@PP: Bóstwo opiekuńcze miasta złości się na mnie. Co muszę uczynić, by je zadowolić? @PO: Bóstwo opiekuńcze wymaga więcej uwagi niż inne bóstwa. Upewnij się, czy nie musi ono mieć więcej niż inne bóstwa w mieście świątyń i miejsc modłów jemu poświęconych i rozważ wydanie pieniędzy na wielką świątynię dla niego. @L@LRozrywka @PP: Nie mogę znaleźć właściwego miejsca na rozrywkę. Gdzie tkwi problem? @PO: Z wyjątkiem karczm rozrywka musi zająć miejsce przy skrzyżowaniach. Również musi znaleźć się tam wolne miejsce, aby pomieścić sceny. @L@PP: Mam mnóstwo rozrywek w mieście, ale nie mam artystów. Dlaczego? @PO: Upewnij się, że masz centrum szkolenia w mieście. Artyści muszą najpierw nauczyć się sztuki i rzemiosła zanim zaczną zabawiać ludność. @L@LP: Dlaczego moja karczma nie pracuje? @PO: Odpowiedzią jest piwo. Upewnij się, że karczma posiada zapas piwa. @L@LUprawa roli @PP: Dlaczego farma wylewowa nie daje plonów? @PO: Sprawdź czy aby blisko farmy jest obóz pracy. Rolnicy z obozu pracy uprawiają ziemię. @L@PP: Ile farm zalewowych może obsłużyć obóz pracy? @PO: To zależy. Przeczytaj o @8obozach&pracy, gdzie wszystko jest wytłumaczone. @L@PP: Zbudowałem przystań rybacką, ale nie mam łodzi. Dlaczego? @PO: Łodzie rybackie są budowane w stoczni. Upewnij się, że miasto ją posiada. @L@LPrzechowywanie i rozprowadzanie @PP: Bazarom brakuje żywności i towarów. Co mogę zrobić, aby zapewnić im pełne półki? @PO: Upewnij się, że zbudowałeś spichlerz i magazyn blisko bazaru. Jeśli kupiec ma do pokonania długą drogę, na bazarze zabraknie wkrótce towarów podczas jego nieobecności. Sprawdź spichlerz i magazyn, aby się upewnić, że te budynki są dobrze zaopatrzone. @L@PP: Jak skuteczniej używać magazynów? @PO: Ostrożnie umieść @4magazyn w mieście i z rozwagą używaj specjalnych komend. Magazyny powinny znajdować się blisko bazarów, doków, monumentów i przemysłów, które potrzbują określonych towarów. Pamiętaj by w pewnych magazynach gromadzić tylko dobra potrzebne okolicznym budynkom. Bliskość przemysłu sprawi, że dostawca nie będzie musiał jeździć daleko z towarem, dzięki czemu nie będzie przerw w produkcji. @L@LMonumenty @PP: Co mogę zrobić, by przyspieszyć budowanie? @PO: Buduj wiele obozów pracy i stwórz cechy budowniczych. Upewnij się również, że miasto ma potrzebne surowce. Wymagana jest cierpliwość: budowanie to praca na całe lata. @L@PP: Potrzebuję specjalnych surowców, aby zbudować monument, ale miasto nie może go wyprodukować i nikt nie chce mi go sprzedać. Czy to jest żart ze strony autorów? @L@PO: Każda misja została gruntownie przetestowana. Autorzy są czasami bardzo przebiegli. W niektórych misjach szlak handlowy zostanie udostępniany dopiero po spełnieniu wszelkich innych wymagań (zwłaszcza wojskowych). Jeśli nie sprostasz pierwszemu zadaniu dostaniesz następne, aby móc otworzyć szlak. Jeśli jednak wciąż nie będziesz mógł sprostać wyzwaniom, to przegrasz misję. Czasami, aby zapewnić sobie materiały, będziesz musiał ciężko pracować, a sukces i tak będzie niepewny. @L@LHandel @PP: Otworzyłem szlak handlowy, ale miasto niczego nie importuje ani nie wysyła. Jak mam zapoczątkować handel? @PO: Odwiedź doradcę handlowego i powiedz mu, co chcesz kupić i sprzedać. Upewnij się również, że masz w mieście magazyn i przystań, jeśli twój partner handlowy dostarcza towary drogą wodną. @L@PP: Próbuję importować żywność. Otworzyłem szlak handlowy i poinstruowałem odpowienio ministra handlu, jednak żywność wciąż nie nadchodzi. Ludzie zaczynają głodować - co mam robić? @L@PA: Upewnij się, że magazyny akceptują żywność. Pamiętaj, że domyślnie nie zbierają one towarów do spożycia. @PP: Pozwoliłem @24ministrowi&handlu zadecydować o poziomie handlowanych dóbr. Skąd mogę mieć pewność, że jego decyzje są słuszne? @PO: Jeśli powiesz ministrowi, by ten zarządzał towarami, sprawdza on populację miasta, którą posiada przemysł oraz które monumenty są aktualnie w budowie. Analizuje te fakty i przedstawia potrzeby miasta. By zobaczyć co on proponuje, kliknij na przyciski kontrolne towarów. Pojawi się liczba, którą proponuje minister. @L@LDomostwa @PP: Ziemie, które przeznaczyłem do zamieszkania znikają. Co się dzieje? @PO: Wszystkie domy muszą być od siebie oddalone na podwójną szerokość drogi. Jeśli tak nie jest, to znikną. Co więcej, napływająca ludność musi dotrzeć do osiedli. Upewnij się, że masz wyraźną drogę pomiędzy miejscem gdzie przybysze wchodzą do miasta i gdzie z niego wychodzą (Trakt Królewski). @L@LZagrożenia @PP: Dlaczego hipopotamy są takie wredne? @PO: Hipopotamy, chociaż są roślinożerne, łatwo się irytują i nie są tolerancyjne wobec intruzów. Nie zbliżaj się do nich. Jeśli nie możesz ich znieść, wyślij oddział wojska."
        }
    }

    message_table_of_contents {
        id: 10
        
        size [30, 28]
        image { id: 47, pos [15, 15] }
        title { text: "Spis treści" }
        subtitle { text: "Kliknij na temat aby zobaczyć pomoc" }
        content {
            text: " @9Najczęściej zadawane pytania @L@LTematy pomocy @L@L@492Abu&Simbel @L@88Akademia @L@488Aleksandryjska&Biblioteka @L@65Apteka @L@2Bazar @L@70Biblioteka @L@81Biuro&architekta @L@L@80Biuro&poborcy&podatkowego @L@358Blokada&drogi @L@85Brama @L@96Browar @L@55Ceglana&piramida @L@88Centrum&rekrutacji @L@75Centrum&szkolenia @L@75Centrum&szkolenia (rozrywka) @L@L@490Cezareum @L@359Chata&myśliwych @L@L@17Data @L@63Dentysta @L@48Długi @L@83Doki @L@22Doradca&polityczny @L@14Doradcy&i&ministrowie @L@57Drogi @L@94Drwal @L@L@50Edukacja @L@L@72Estrada @L@L@470Farbiarnia @L@L@45Farmy (zobacz też konkretną farmę) @L@90Farma&granatów @L@90Farma&grochu @L@91Farma&henny @L@360Farma&hodowlana @L@91Farma&lnu @L@91Farma&jęczmienia @L@L@90Farma&sałaty @L@89Farma&zboża @L@29Festiwale @L@37Fort @L@1Garncarz @L@363Gildia&kamieniarzy @L@363Gildia&murarzy @L@L@363Gildia&stolarzy @L@363Gildie&konstrukcyjne @L@369Główny&budowniczy @L@92Glinianka @L@47Handel @L@L@99Jubiler @L@L@95Kamieniołomy @L@67Kaplica @L@74Karczma @L@L@7Klawisze&kontrolne @L@354Kompleks&świątyń&Bastet @L@350Kompleks&świątyń&Ozyrysa @L@352Kompleks&świątyń&Ptaha @L@351Kompleks&świątyń&Ra @L@353Kompleks&świątyń&Setha @L@370Konstrukcja&monumentów @L@95Kopalnia&granitu @L@95Kopalnia&kamienia @L@361Kopalnia&kamieni&szlachetnych @L@93Kopalnia&miedzi @L@L@95Kopalnia&piaskowca @L@95Kopalnia&wapienia @L@93Kopalnia&złota @L@66Kostnica @L@98Kowal @L@478Królewskie&Grobowce @L@L@473Lampiarnia @L@489Latarnia&z&wyspy&Faros @L@64Lekarz @L@4Magazyn @L@32Mapa&świata @L@371Mastaba @L@368Mauzoleum @L@12Menu&opcji @L@11Menu&plików @L@L@13Menu&pomocy @L@56Mieszkania @L@27Minister&edukacji @L@30Minister&finansów @L@24Minister&handlu @L@373Minister&monumentów @L@28Minister&rozrywki @L@29Minister&wierzeń @L@21Minister&wojny @L@20Minister&zatrudnienia @L@26Minister&zdrowia @L@25Minister&żywności @L@58Most @L@85Mur @L@356Nabrzeże&okrętów&wojennych @L@84Nabrzeże&rybne @L@357Nabrzeże&transportowców @L@23Nadzorca&wskaźników @L@18Nakładki @L@L@372Obelisk @L@8Obóz&pracy @L@L@35Oceny @L@37Oddziały&wojskowe @L@L@79Ogród @L@15Okno&finansów @L@16Okno&populacji @L@365Okręt&wojenny @L@L@77Pałac @L@19Panel&kontrolny @L@73Pawilon @L@48Pieniądze @L@41Pisarze @L@366Place&festiwalowe @L@494Plagi @L@54Pochylona&piramida @L@79Posąg @L@86Posterunek&policji @L@40Pracownicy @L@38Prawdziwa&piramida @L@31Premier @L@97Producent&papirusu @L@98Producent&rydwanów @L@58Prom @L@L@46Przemysł @L@33Przyciski&budowli @L@39Przyrost&populacji @L@477Rabusie @L@51Religia @L@355Remiza&strażacka @L@L@78Rezydencja @L@87Rozkazy @L@49Rozrywka @L@76Sąd @L@375Schodkowa&piramida @L@362Sfinks @L@2Specjalne&rozkazy&bazaru @L@4Specjalne&rozkazy&magazynu @L@3Specjalne&rozkazy&spichlerza @L@3Spichlerz @L@367Statek&transportowy @L@82Stocznia @L@71Stragan @L@85Struktury&obronne @L@62Studnia @L@68Szkoła @L@67Świątynia @L@69Świątynia&Słońca @L@60Tkacz @L@57Trakt&królewski @L@24Trybut @L@56Urok&okolicy @L@L@42Wędrowcy @L@34Wiadomości @L@85Wieża @L@44Woda&pitna @L@52Wojna @L@35Wskaźnik&dobrobytu @L@35Wskaźnik&królestwa @L@35Wskaźnik&kultury @L@35Wskaźnik&monumentów @L@364Wypalacz&cegieł @L@39Zadowolenie&mieszkańców @L@53Zdrowie&mieszkańców @L@94Zbieracz&trzciny @L@36Zbrodnia @L@43Zatrudnienie @L@L@479Zoo @L@61Źródło&wody @L@45Żywność @L@LHistoria @L@L@493Abu&Simbel @L@481Aleksandryjska&Biblioteka @L@159Apteki @L@L@161Balsamowanie @L@L@380Bastet,&Isis,&Hathor @L@199Bazar @L@164Biblioteki&i&literatura @L@L@196Broń @L@390Cegły @L@L@482Cezareum @L@395Dary&pogrzebowe @L@158Dentyści @L@L@475Dolina&Królów @L@175Dom&Faraona @L@152Domostwa @L@192Drewno&i&jego&użycie @L@153Drogi @L@166Dzieci @L@393Festiwale @L@198Garncarstwo @L@190Glina @L@L@495Największe&plagi @L@177Handel @L@L@469Henna @L@186Hodowla&bydła&i&rybołóstwo @L@L@388Imigracja @L@396Inne&monumenty @L@L@382Jubilerzy @L@385Kamieniarze @L@162Kaplice&i&świątynie @L@384Kapłani @L@L@193Kopalnie @L@169Kuglarze @L@474Lampy @L@487Latarnia&z&wyspy&Faros @L@189Len @L@6Magazyn @L@381Malaria @L@394Mastaba @L@160Medycyna @L@170Muzyka @L@154Nawadnianie @L@L@157Nil @L@L@397Obelisk @L@L@176Ogrody&i&sztuka @L@476Olej @L@187Owoce&i&warzywa @L@376Ozyrys,&Sebek,&Min @L@392Piramidy @L@194Piwo @L@398Płótno&i&tkactwo @L@L@173Podatki&i&pieniądze @L@383Polowania @L@167Populacja @L@L@155Praca @L@183Prawo @L@L@195Producent&papirusu @L@151Przemysł @L@378Ptah,&Amon,&Thoth @L@L@377Ra,&Ma'at&i&Horus @L@399Religia @L@165Rozrywka @L@174Rządy&i&biurokracja @L@472Rzemieślnicy @L@379Seth,&Anubis,&Sekhmet @L@391Sfinks @L@387Skrybowie @L@5Spichlerze @L@168Społeczeństwo @L@179Statki&i&ich&produkcja @L@389Stolarze @L@182Struktury&obronne @L@156Studnie&i&źródła&wody @L@L@163Szkoły&i&edukacja @L@176Sztuka&publiczna @L@L@171Taniec @L@188Trzcina @L@L@150Uprawa&ziemi @L@184Wojsko @L@L@181Wrogowie @L@386Wypalacz&cegieł @L@185Zboże&i&jęczmień @L@191Złoto&i&kopalnie&złota @L@L@480Zoo"
        }
    }
    
    message_file_menu {
        id: 11
        
        size [30, 28]
        title { text: "Menu 'Plik'" }
        subtitle { text: "Kontrolki Gry" }
        content {
            text: "Z Menu 'Plik' możesz rozpocząć nową grę, zacząć ponownie obecną misję, załadować poprzednią grę, zapisać grę, wymazać grę i wyjść z gry."
        }
    }
    
    message_optons_menu {
        id: 12
        
        size [30, 28]
        title { text: "Menu 'Opcje'" }
        subtitle { text: "Kontrolki Gry" }
        content {
            text: "Użyj menu 'Opcje', aby zmienić wygląd i sposób mówienia Faraona. Użyj opcji Pokaż, aby dostosować swój podgląd, DŹWIĘK mowy i muzyki.  Ustawienie prędkości zmienia częstotliwość, z którą płynie czas w grze. Wybierz wersję miasta (Klasyczne lub Egipskie) przez wybór opcji miasta.  Na koniec możesz zmienić  poziom trudności w jakimkolwiek momencie gry używając opcji 'Poziom trudności'. @PSprawdź jednak, jaki wynik jest przypisany poziomowi trudności. Jeśli zmienisz poziom trudności w czasie gry, Twój wynik zostanie przeliczony na najłatwiejszym poziomie na którym grałeś. @PSposób wyświetlania wiadomości podczas gry określa się przy pomocy ustawień Wiadomości. Większość wiadomości pojawia się w osobnym oknie. Gra zatrzymuje się wówczas, dopóki gracz nie zamknie okna. Wybranie odpowiednich ustawień Wiadomości pozwala wyłączyć tę funkcję dla niektórych otrzymywanych wiadomości. W tym celu na liście kategorii wystarczy wskazać myszką rodzaje wiadomości, które mają się pojawiać jako komunikaty jedynie u góry ekranu. @PTrafią one także na @34listę&wiadomości. Po wybraniu z listy opcji 'Można spełnić prośbę' zamawiane towary będą automatycznie dostarczane z miejskich magazynów, kiedy tylko zostaną przygotowane do wysyłki. @POpcja Przyspieszenie budowania pozwala z kolei skorzystać podczas wznoszenia niektórych @370budowli z pomocy bogów. Włączenie tej opcji sprawia, że jeden z bogów może zesłać na budowniczych swe błogosławieństwo. Bogów raduje wznoszenie tylko pewnych typów budowli, a mianowicie piramid i mastab."
        }
    }

    message_help_menu {
        id: 13
        
        size [30, 28]
        title { text: "Menu 'Pomoc'" }
        subtitle { text: "Kontrolki Gry" }
        content {
            text: "Menu Pomoc zawiera listę tematów o wszystkim, co musisz wiedzieć, by grać w Faraona. W dolnej części spisu treści możesz też wybrać wiele haseł historycznych. @P„Podpowiedzi” to małe dymki z tekstem, które pojawiają się po najechaniu kursorem na jakiś element.  „Pełne” wyświetla je niemal do wszystkiego w grze.  „Część” wyłącza je, z kilkoma wyjątkami, takimi jak @18nakładki i raporty z pałacu w twoim mieście.  „Wył.” całkowicie wyłącza podpowiedzi. @P„Ostrzeżenia” to krótkie komunikaty pojawiające się u góry ekranu.  Możesz je wyłączyć, gdy już nabierzesz wprawy w grze."
        }
    }
    
    message_overseers {
        id: 14,
        
        size [30, 28]
        title { text: "Menu 'Nadzorcy'" }
        subtitle {
            text: "Kontrolki Gry"
        }
        content {
            text: "Użyj menu 'nadzorcy' aby odwiedzić ministrów. Menu zawiera każdego ministra z osobna."
        }
    }
    
    message_game_control_money_display_window {
        id: 15,
        
        size [30, 28]
        title {
            text: "Okno 'Pieniądze'",
        }
        subtitle {
            text: "Kontrolki Gry",
        }
        content {
            text: " Pokazuje braki w skarbcu miasta. Liczba zaznaczona na czerwono oznacza dług. Więcej na temat przychodów zobaczysz w @48pieniądzach."
        }
    }
    
    message_game_control_population_display {
        id: 16,
        
        size [30, 28]
        title {
            text: "Okno 'Ludność'",
        }
        subtitle {
            text: "Kontrolki Gry",
        }
        content {
            text: "Okno pokazuje liczbę mieszkańców miasta. Pamiętaj, że nie wszyscy mieszkańcy są robotnikami. Podążaj za linkiem, aby przeczytać o @39ludności i robotnikach w grze."
        }
    }
   
    message_game_control_date_display {
        id: 17,
        
        size [30, 28]
        title {
            text: "Pokaż datę",
        }
        subtitle {
            text: "Kontrolki Gry",
        }
        content {
            text: "Okno pokazuje obecny miesiąc i rok. Dla ułatwienia użyj współczesnego kalendarza. Jeśli czas mija zbyt szybko lub zbyt wolno, to użyj Ustawień Prędkości w @12Opcje&Menu."
        }
    }
    
    message_overlay_selector {
        id: 18,
        
        size [30, 28]
        title {
            text: "Wybierz nakładki",
        }
        subtitle {
            text: "Kontrolki Gry",
        }
        content {
            text: "'Wybierz nakładki' umożliwia spojrzenie na miasto pod różnymi  kątami. Nakładki są kluczem do planowania miasta oraz do gospodarowania nim. @PWybierając nakładkę zobaczysz tylko budynki i przechodniów, którzy odnoszą się bezpośrednio do wybranego raportu. Inne budynki są zazwyczaj zastąpione kolumnami. W większości przypadków kolumny oznaczają dostęp do poszczególnych usług lub funkcji miejskich. Im wyższa kolumna, tym lepszy dostęp do usług. @PWyjątki od reguły to nakładki ryzyka, problemów, potrzeb i nakładka 'Ukryj Urwiska'. Przy użyciu nakładek ryzyka domostwa i inne budynki są zastąpione kolumnami, a im wyższa i bardziej czerwona jest kolumna, tym większe jest ryzyko.  @PNakładka 'Problemy' pokazuje te budynki, które nie działają jak należy lub te, w których kryje się poważny problem. Ikony symbolizujące problem pokazują się na górze budowli. Nakładka pokazuje również przewoźników którzy nie mogą pracować, ponieważ nie mają dokąd wozić towarów lub żywności. @PPrzy użyciu Nakładki 'Potrzeba', miasto i jego ziemie są zastąpione przez  różne bloczki. Złote bloki oznaczają obszary, które są najbardziej pożądane przez ludność. Im bardziej brązowy jest bloczek, tym mniej atrakcyjne są dane obszary. @PJeśli widok jest przesłonięty przez urwiska, można je na chwilę ‘wyprostować’ przy pomocy funkcji Ukryj urwiska. Jeśli w skałach znajdują się jakieś grobowce królewskie, po wybraniu tej opcji można oglądać ich wnętrze. @PNakładka 'Woda' jest trochę inna, niż reszta. Dostęp do nośników wody pokazany jest poprzez błękitne kolumny. Im wyższa jest kolumna, tym lepszy jest dostęp do wody. Ta Nakładka pokazuje również tereny wspomagające struktury związane z wodą i tereny mające dostęp do wody pitnej i studni. Ciemny błękit oznacza domostwo, które posiada wodę ze studni, a jasny błękit ziemie, które mają niezbędne wody gruntowe do zaopatrzenia studni lub innych budowli wymagających dostępu do wody. @PNajlepszy sposób na poznanie Nakładek to eksperymentowanie nimi. Gdy zrozumiesz informacje na określany temat, będziesz mógł wydajniej zaplanować miasto."
        }
    }

    message_control_panel_toggle {
        id: 19,
        
        size [30, 28]
        title {
            text: "Panel kontrolny",
        }
        subtitle {
            text: "Panel kontrolny Gry",
        }
        content {
            text: "Klawisz pozwala ukryć lub pokazać panel kontrolny. Ukryty panel pozwala zobaczyć więcej terenu gry, ale może też sprawić, że niektóre kontrolki będą trudniej dostępne. Decyzja o ukryciu panelu należy do Ciebie."
        }
    }

    message_overseer_workers {
        id: 20,
        
        size [30, 28]
        title {
            text: "Minister zatrudnienia",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "Twój minister zatrudnienia prowadzi zapis wszystkiego, co dotyczy siły roboczej: liczbę nowych miejsc pracy w każdym z sektorów, liczbę niezatrudnionych robotników i obecną roczną skalę zarobków przypadającą na dziesięciu robotników. Pomaga zarządzać robotnikami. @PPoradź się ministra zatrudnienia przy ustalaniu zarobków w mieście. Zobaczysz zarobki płacone robotnikom przez Ciebie i te, które są płacone w całym Egipcie. Użyj klawiszy 'przewijaj', aby zastosować zarobki, które chcesz wypłacić robotnikom. Płacąc większe stawki niż inne Miasta w Egipcie możesz zwiększyć wskaźnik @39nastrojów i przyciągnąć @39imigrantów. Płacąc mniej zaoszczędzisz pieniądze, ale równocześnie może to zaniepokoić mieszkańców i spowodować emigrację.   @PMożesz również zwrócić się do ministra zatrudnienia, aby ustalił priorytety użycia siły roboczej. Jeśli nie ustalisz pierwszeństwa, minister wyznaczy robotników, którzy mu odpowiadają. Zazwyczaj stara się on na samym początku uzupełnić sektor produkcji żywności, potem zajmuje się przemysłem. Jeśli chcesz ustalić nowe priorytety, na przykład wojskowe, kliknij na temat 'wojskowe'. Pojawi się panel z liczbami. Ustaw 'wojskowe' na pierwszym miejscu i kliknij liczbę jeden. Pojawi się symbol kłódki przy 'wojskowych' pokazując, które tematy mają pierwszeństwo. Następna kategoria którą wybierasz automatycznie staje się priorytetem z liczbą dwa. Możesz wyznaczyć pierwszeństwo każdemu sektorowi.  @PUWAGA: gdy ustalasz pierwszeństwo, minister zatrudnienia przenosi wszystkich robotników do danego sektora. Może to zostawić niektóre sektory bez siły roboczej. Miasto nie przetrwa, jeśli jeden z sektorów przemysłu będzie całkowicie nieproduktywny. W przypadku braku siły roboczej możesz być zmuszony często zmieniać pierwszeństwo, aby zapewnić pracę wszystkim sektorom. @L@LWięcej informacji i krótką historię starożytnego Egiptu w aspekcie siły roboczej zbierzesz klikając @155tutaj."
        }
    }

    message_overseer_military {
        id: 21,
        
        size [30, 28]
        title {
            text: "Minister wojny",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "@PMinister wojny zarządza kompaniami i statkami całego miasta. @PMinister wojny sporządza raport zarówno o armii, jak i flocie.  W raporcie o armii krótko podaje liczebność i możliwości każdej z kompanii. Prowadzi zapis ich morale i poziomu doświadczenia, może również wyznaczyć kompanię na usługi Królestwa. Jeśli tylko inne miasto wymaga pomocy, wysyła kompanie. Odwiedź jedną ze swych kompanii poprzez kliknięcie 'Idź do kompanii'. Możesz również rozkazać kompanii powrócić do Fortu z raportem o stanie armii. @PKliknij klawisz w dolnym prawym rogu, aby obejrzeć raport o stanie okrętów i statków transportowych. Minister zda sprawozdanie o okręcie, kondycji załogi i sile kadłuba. Może również wysłać okręty na pomoc Faraonowi lub innemu miastu, jeśli zajdzie taka potrzeba. Kliknij 'Idź do okrętu', aby odwiedzić załogę lub kliknij 'Powrócić do przystani', aby odesłać okręt z powrotem do doków. @PMinister wojny zdaje również świeże raporty z działalności wojsk poza  miastem. Powiadomi Cię o zbliżaniu się wroga lub o napływających prośbach o pomoc militarną. @PDowiesz się więcej o wojnie w Faraonie klikając @52tutaj. @L@LStarożytni Egipcjanie zbierali pieniądze na utrzymanie armii i floty. Kliknij @184tutaj, a dowiesz się więcej o starożytnych wojnach."
        }
    }

    message_overseer_political {
        id: 22,
        
        size [30, 28]
        title {
            text: "Doradca polityczny",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "Doradca Polityczny zarządza dyplomacją.   @PProwadzi on rejestr wszystkich próśb napływających z innych miast lub ze strony Faraona. Zna stan zaopatrzenia @4magazynów i powiadomi Cię, czy jesteś w stanie sprostać zamówieniu. Możesz więc nakazać mu, aby wysłał towary. Dobrze jest spełniać prośby innych miast i Faraona tak szybko, jak to jest możliwe. Zignorowanie prośby może osłabić handel lub nawet sprowokować atak ze strony innego miasta. Późne wysłanie towarów jest lepsze niż odmowa ich wysłania. @PDoradca polityczny pomaga również zarządzać oszczędnościami. Wie ile zaoszczędziłeś i zna poziom Twoich zarobków. Rodzinne oszczędności przechodzą z misji na misję, chyba że załamie się władza centralna w Egipcie (pomiędzy początkami okresów). Doradca polityczny zmieni Twoje zarobki, jeśli mu to rozkażesz. Po prostu kliknij na klawisz pokazujący Twój obecny dochód, a gdy pokaże się lista tytułów wraz z zarobkami wybierz nowy poziom zarobków. Pamiętaj, że Egipcjanie nie pozostają obojętni widząc jak ktoś dostaje więcej pieniędzy, niż jest wart. @PJeśli chcesz wydać część oszczędności swojej rodziny, doradca polityczny przeprowadzi tę transakcję. Możesz przeznaczyć dar dla Egiptu (dla innego przywódcy lub ludzi z innego Miasta) lub możesz go ofiarować skarbcowi miasta.  @PWysłanie daru dla Egiptu może bardzo poprawić wskaźniki @35królestwa. Jeśli Twoja rodzina zaoszczędziła wiele, możesz wybrać spośród trzech darów. Nie bądź zbyt hojny. Jeśli będziesz wysyłał dary zbyt często, odbiorcy zaczną ich oczekiwać i mogą rozgniewać się, jeśli dary zaprzestaną przychodzić. Obdarowywani oczekują również, że każdy dar będzie bardziej drogocenny niż poprzedni. Gdy zdecydujesz się wysłać dar, doradca polityczny przypilnuje, aby dotarł on w nienaruszonym stanie. @PMożesz ofiarować Twoje rodzinne oszczędności do skarbca miejskiego. Może to okazać się dobrym pomysłem, zwłaszcza, że mogą one uratować miasto przed długami. Dług może być bardzo drogi. Królestwo pożyczy miastu pieniądze, lecz pożyczki kosztują. Dowiesz się więcej o pieniądzach klikając @48tutaj. @PPonadto doradca polityczny zna wskaźniki królestwa w stosunku do całego Egiptu. Źródłem informacji jest twój @23nadzorca&wskaźników."
        }
    }
    
    message_overseer_ratings {
        id: 23,
        
        size [30, 28]
        title {
            text: "Nadzorca wskaźników",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "Nadzorca wskaźników pokazuje obecny stan rozwoju kultury, bogactwa i notowań Królestwa wraz z celami, jakie ma osiągnąć społeczeństwo. Kliknij na wskaźniki, a Nadzorca Notowań powie ci, jak je poprawić i co stoi temu na przeszkodzie. Możesz zobaczyć pozycję miasta w notowaniach patrząc na kolumny powyżej wszystkich notowań. Gdy osiągniesz cel postawiony miastu, kolumna zostaje uwieńczona. @PJeśli miasto posiada @77pałac, możesz szybko sprawdzić jego wskaźniki trzymając mysz na Pałacu. Pokażą się małe okna przedstawiające notowania wraz z poziomem bezrobocia w mieście. @PWięcej informacji o notowaniach i ich roli w grze uzyskasz klikając @35tutaj."
        }
    }

    message_overseer_commerce {
        id: 24,
        
        size [30, 28]
        title {
            text: "Minister handlu",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "Minister handlu kontroluje przemysł, stan magazynów oraz prowadzi spis zapasów, zamówień i cen towarów na całym świecie. Wie jaka ilość każdego produktu jest przechowywana w mieście i powie Ci, czy przedmiot może być importowany lub eksportowany.   @PMinister handlu dostarcza również danych o obecnym stanie przemysłu. Z jego pomocą możesz rozkręcić przemysł miasta na pełne obroty lub go spowolnić umieszczając towary w magazynach. Składowane towary gromadzi się szybciej ponieważ nikt nie może ich użyć. Nie mogą zostać sprzedane, a kupcy bazarowi nie mogą ich dostarczyć klientom. Jeśli magazyny gromadzą surowce, to do producentów nie trafi żaden transport danego surowca. Możesz gromadzić poszczególne towary, aby przygotować się na późniejsze większe zapotrzebowanie lub aby w przyszłości zbudować na nich przemysł, który będzie ich potrzebował.   @PAby zamknąć przemysł lub magazynować produkt, kliknij na przedmiot na liście ministra handlu. Na ukazanym panelu pojawią się klawisze z różnymi opcjami. @PMinister handlu pomoże Ci również uruchomić handel. To on zatwierdza towary do importu lub eksportu w oparciu o otwarte przez Ciebie szlaki handlowe. Gdy zdecydujesz się na handel danym artykułem, to wybierz go klikając na temat. Możesz określić ministrowi handlu jaka ilość towaru powinna znajdować się w magazynach. Możesz także zdać się na jego osąd i pozwolić mu importować i eksportować żywność i towary według uznania. Minister wykonuje swój zawód od dłuższego czasu i podejmuje inteligentne decyzje.  @PGdy importujesz, minister skupuje towary tak długo, aż osiągnie określony przez Ciebie poziom (lub jeśli kieruje się swoim doświadczeniem kupi tyle, aby nadwyżki znalazły się w magazynie). Gdy eksportujesz, minister sprzedaje nadwyżki towarów. Ocenia on miasto i jego potrzeby i nie sprzeda towaru, jeśli jego niedostatek spowoduje zagrożenie dla sprawnego funkcjonowania któregoś z sektorów gospodarki. Minister jest wyczulony na zmiany w liczbie ludności i rewiduje swe decyzje po ich nastąpieniu. @PWprowadzenia @46Przemysł, @45Żywność i @47Handel pomogą Ci zrozumieć niuanse handlu."
        }
    }
    
    message_overseer_granaries {
        id: 25,
        
        size [30, 28]
        title {
            text: "Minister żywności",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "Istnieją nierozerwalne związki między żywnością i ludnością. Minister żywności prowadzi spis ludności i spożywanej przez nią żywności. @PMinister żywności udziela informacje o mieście i ludności za pomocą trzech różnych wykresów. Pierwszy wykres, który zobaczysz pokazuje Ludność/Historię. Ten wykres ukazuje przyrost ludności w czasie. Jeśli miasto radzi sobie dobrze, raport będzie pokazywał ciągły wzrost.  @PZ prawej strony wykresu Ludność/Historia znajdują się mniejsze wykresy: wykres spisu ludności i wykres społeczeństwa. Kliknij na jeden z nich, aby go powiększyć i umieścić pośrodku ekranu.   @PWykres spisu ludności pokazuje demograficzny opis wieku ludności - jest on przydatny przy przewidywaniu wzrostu ewentualnej siły roboczej. Dzieci i starcy nie pracują, ale konsumują produkty, piją piwo i tłuką wyroby garncarskie!  @PWykres społeczeństwa pokazuje obraz mieszkańców według ich zarobków, które mierzy się jakością ich domostw. Bardzo bogaci mieszkańcy (pisarze) nie zajmują się pracą fizyczną, więc gdy miasto bogaci się, jego siła robocza zmniejsza się. Pisarze, choć nie przyczyniają się do wzrostu siły roboczej, to płacą wysokie podatki do pałacowych skarbców.  @PPowyższe wykresy dostarczają przydatnych informacji. Pierwsza linia określi jaką liczbę ludzi możesz wyżywić i utrzymać przy obecnym poziomie żywności i stanie gospodarki oraz pokazuje przewidywane trendy w oparciu o poziom imigracji i emigracji. Minister orientuje się także, ilu ludzi miasto może pomieścić w domostwach, ile żywności mogą zgromadzić spichlerze i ilu imigrantów przybyło w poprzednim miesiącu. @PSprawdzenie poszczególnych wprowadzeń @39Ludność i @45Żywność może być pomocne w zrozumieniu znaczenia ministra żywności."
        }
    }
    
    message_overseer_public_health {
        id: 26,
        
        size [30, 28]
        title {
            text: "Minister zdrowia",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "@PMinister Zdrowia składa raporty na temat zdrowia mieszkańców. Kontroluje liczbę lekarzy, dentystów, aptek i kostnic w mieście. Chcąc uzyskać więcej informacji na temat zdrowia w poszczególnych sektorach miasta, użyj nakładki @18zdrowie. @PMinister zdrowia orientuje się w zagrażających miastu poszczególnych czynnikach ryzyka zdrowia (malarii czy choroby). Prowadzi również spis populacji i jej zadowolenia z usługi medycznych.  @PWprowadzenie @53Zdrowie pomoże Ci zrozumieć znaczenie zdrowia w całym mieście."
        }
    }
    
    message_overseer_learning {
        id: 27,
        
        size [30, 28]
        title {
            text: "Minister edukacji",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "Minister edukacji informuje o stanie oświaty w mieście. Zdaje raport o liczbie działających szkół i bibliotek, ile osób może korzystać z istniejących struktur oświatowych. Szacuje równość dostępu do oświaty, jak i również składa raport o żądaniach mieszkańców.  @PAby obejrzeć raport o oświacie miasta, użyj nakładki @18oświata. Zobacz również wprowadzenie @50Oświata, aby uzyskać więcej informacji na ten temat. @L@LAby dowiedzieć się więcej o oświacie w starożytnym Egipcie, kliknij @163tutaj."
        }
    }

    message_overseer_diversions {
        id: 28,
        
        size [30, 28]
        title { text: "Minister rozrywki" }
        subtitle { text: "Kontrolka Gry"  }
        content {
            text: "@PMinister rozrywki orientuje się w ilości scen, podestów, muzyków i żonglerów w mieście. Liczba scen jest ważniejsza od liczby straganów, podestów i pawilonów. Minister rozrywki zdaje również raport z liczby karczm, które zabawiają gawiedź. Szacuje ilość osób mogących korzystać ze scen i ocenia satysfakcję mieszkańców z rozrywki.  @PMożesz zajrzeć do wprowadzenia @49Rozrywka, aby dowiedzieć się więcej o jej roli w mieście."
        }
    }

    message_overseer_temples {
        id: 29,
        
        size [30, 28]
        title {
            text: "Minister wierzeń",
        }
        subtitle {
            text: "Kontrolka Gry",
        }
        content {
            text: "@PMinister wierzeń wie jacy bogowie są czczeni w mieście i czy miasto ma bóstwo opiekuńcze. Być może najważniejsze jest to, że również prowadzi spis ulubionych bóstw. Zdaje raport z miejsc modłów i świątyń w mieście oraz donosi, jeśli ludzie żądają szerszego dostępu do tych przybytków. Może również pomóc w zaplanowaniu festiwalu.  @PGdy chcesz mieć w mieście festiwal, to kliknij na temat 'Zaplanować Nowy Festiwal'. Wybierz boskiego patrona oraz zaplanuj wielkość festiwalu. Ponieważ festiwal wymaga znacznych wydatków i długiego planowania, miasto może zorganizować tylko dwa festiwale w ciągu 12 miesięcy. Pamiętaj, że musisz również posiadać @366plac&festiwalowy zanim zorganizujesz festiwal. Aby zorganizować wielki festiwal miasto musi również mieć dość piwa. @PMinister wierzeń zna preferencje religijne mieszkańców. @PPrzeczytaj o @51Religii, aby dowiedzieć się więcej o wadze oddawania czci bogom. @L@LReligia miała fundamentalne znaczenie w życiu starożytnych Egipcjan. Kliknij @399tutaj."
        }
    }

    message_overseer_treasury {
        id: 30,
        
        size [30, 28]
        title { text: "Minister finansów" }
        subtitle { text: "Kontrolka Gry" }
        content {
            text: "Minister finansów dysponuje wiedzą o każdej transakcji i pieniądzach trafiających do kas miasta. Po przejrzeniu jego zapisów możesz oszacować koszty wzrostu przychodów. @PInformacje o podatkach umieszczane są u góry ekranu ministra finansów. Użyj klawiszy przewijania przy wysokości podatków, aby określić ich wielkości. Ustawienie ich na poziomie 9 procent uważane jest przez mieszkańców jako rozsądne. Podniesienie ich stopy powyżej 9 procent może ich rozzłościć i zahamować imigrację lub wygnać część ludności. Im dłużej podatki pozostają na wysokim poziomie, tym bardziej źli są poddani. Dowiesz się więcej o mieście, klikając @39tutaj. @PTen krótki opis pokazuje również ile podatków zostało ściągniętych, ilu mieszkańców jest płatnikami podatków i ile pieniędzy nie zebrano z powodu zbyt małej liczby poborców. Aby oszacować ilość osób uchylających się od płacenia użyj nakładki @18podatki. Bądź świadom tego, że mieszkańcy oburzą się, jeśli będą musieli płacić podatki, podczas gdy inni nie będą nimi obciążeni.   @PKrótki opis wyszczególnia przychody z podatków, darów i eksportu.   @PPoniżej małej listy przychodów jest bardziej obszerna lista wydatków. Pensje i koszty budów będą najbardziej obciążały budżet miasta, chociaż import może być również dość kosztowny. @PLewa strona listy pokazuje cele zrealizowane w poprzednim roku. Możesz sprawdzić, czy w bieżącym roku poszczególne wydatki rosną i wymykają się spod kontroli w porównaniu z ubiegłym. @PWprowadzenie @48Pieniądz dostarcza więcej rad na temat budżetu. Wprowadzenie @80Podatki&i&Zbieranie&podatków jest równie pomocne."
        }
    }

    message_chief_overseer {
        id: 31,
        
        size [30, 28]
        title { text: "Premier" }
        subtitle { text: "Kontrolka Gry" }
        content {
            text: "Premier prowadzi konsultacje z resztą ministrów i dostarcza ogólny opis stanu miasta. Jest najwłaściwszą osobą, z którą należy się spotkać, gdy nie jesteś pewien potrzeb miasta. Pilne potrzeby zaznaczone są na żółto, a poważne problemy na biało. Kliknij na problem, aby otrzymać radę w jaki sposób może zostać rozwiązany oraz na linki odnoszące się do innych doradców pomocnych w rozwiązaniu problemów. @PPremier informuje również o stanie Nilu i przewiduje następny wylew. @PInni ministrowie zdają sprawozdania Premierowi i powinieneś dokładnie rozważyć to, co mają do powiedzenia. Poza Tobą, to oni mają najwięcej do powiedzenia na temat stanu miasta. Słuchanie ostrzeżeń może uchronić Cię przed klęską."
        }
    }

    message_world_map {
        id: 32,
        
        size [30, 28]
        title { text: "Mapa świata" }
        subtitle { text: "Kontrolki Gry" }
        content {
            text: "Mapa świata ukazuje inne ważne miasta świata. Być może jej najważniejszą funkcją jest określenie @47partnerów&handlowych. @PMiasta na których powiewa flaga będą z Tobą handlować. Kliknij na takie miasto, aby zobaczyć jakie towary są mu potrzebne i również jaki jest koszt  otwarcia szlaków handlowych. Kliknij 'Otwórz szlak handlowy', aby rozpocząć handel.  @PJeśli wysłałeś kompanie lub okręty, to możesz śledzić ich postępy na mapie świata. Możesz również zobaczyć zbliżające się ku miastu armie wroga.  @PPrzeczytaj wprowadzenia @47Handel, @52Wojna&i&Pokój i wprowadzenia @24Minister&handlu. Chcąc uzyskać więcej informacji na ten temat użyj mapy świata."
        }
    }

    message_building_buttons {
        id: 33,
        
        size [30, 28]
        title { text: "Klawisze budownictwa" }
        subtitle { text: "Kontrolki Gry" }
        content {
            text: "Klawisze te pozwalają w zasadzie na umieszczanie budowli na obszarach gry. Na klawiszu pokazana jest cena budowli. Gdy wybierzesz strukturę do zbudowania, jej obraz przyczepi się do kursora. Przesuwając kursor po terenie, na którym można ową budowlę usytuować obraz będzie zielony, jeśli na danym terenie nie można jej postawić - czerwony. @L@LUzyskasz dostęp do pomocy na temat budynków poprzez kliknięcie na istniejące struktury prawym klawiszem myszy lub poprzez wybranie ich z menu 'Budynki' w części @10Spis&Treści."
        }
    }
    
    message_game_control_messages {
        id: 34,
        
        size [30, 28]
        title { text: "Komunikaty" }
        subtitle { text: "Kontrolki Gry" }
        content {
            text: "Gdy dzieje się coś bardzo ważnego w mieście lub poza nim otrzymujesz komunikat opisujący zdarzenie. Niektóre komunikaty są pilne i wymagają szybkiej odpowiedzi. Mogą być żądaniami od Faraona lub innych miast albo mogą mieć na celu zwrócenie Twojej uwagi na konkretne problemy. @PZ nadejściem nowego komunikatu klawisz 'Komunikat' na panelu kontrolnym zapala się i rozbrzmiewa dźwięk. Kliknij na klawisz przeczytaj komunikat. Jeśli sprawa jest bardzo pilna, to komunikat jest dostarczany bezpośrednio i pokazuje się ekran tematyczny. Jeśli komunikat ma zwrócić Twoją uwagę na problem w mieście, możesz kliknąć na klawisz komunikat, aby udać się bezpośrednio do miejsca zaistnienia problemu. @PInne komunikaty zawierają instrukcje pomagające jeszcze lepiej zarządzać miastem. Te komunikaty są przydatne, jako że uczą Cię podstawowych zasad gry oraz ustalania krótkoterminowych celów. Jeśli sprostasz tym celom będziesz mógł przejść do następnego etapu gry. Tego rodzaju komunikaty są zaznaczone na niebiesko w liście komunikatów. @PMożesz kasować komunikaty po ich przeczytaniu klikając prawym przyciskiem myszy na temat. Gdy usuniesz komunikat z listy, znika on na zawsze. Możesz oczywiście wybrać opcję zachowania komunikatu na przyszłość."
        }
    }

    message_ratings {
        id: 35,
        
        size [30, 28]
        title { text: "Wskaźniki" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "Wskaźniki odzwierciedlają stan miasta i to, jak radzisz sobie jako przywódca. Do określania wyników miasta używane są różne wskaźniki: Kultura, Bogactwo, Królestwo i Budowle. @L@LKULTURA @PWskaźnik Kultury określa ilu mieszkańców ma dostęp do @49rozrywki, @50oświaty, @53zdrowia i @51religii. Wskaźnik kultury wyznacza nie tylko liczbę obiektów, którymi dysponujesz, ale również różnorodność. Aby uzyskać najlepszy wskaźnik kultury upewnij się, czy mieszkańcy mają wiele możliwości korzystania z niej. Oznacza to łatwy i powszechny dostęp do wielu form rozrywki, zdrowia (oprócz Aptek - nie mają one wpływu na temat Wskaźnik Kultury) i religii. Dla bogatszych obywateli dostęp do bibliotek i szkół musi być duży, co zapewni Ci wysoki wskaźnik. @PAby uzyskać najwyższy wskaźnik kultury, spróbuj wybudować @479zoo. Jest to niezbędny warunek dla osiągnięcia wskaźnika kultury powyżej 75. Aby sprawdzić, czy możliwe jest uruchomienie zoo, kliknij przycisk Rozrywka. @L@LDOBROBYT @PWskaźnik dobrobytu szacuje bogactwo miasta i jego stabilność finansową.  Wskaźnik ten nie ogranicza się jedynie do skarbca miasta: bierze również pod uwagę bogactwo mieszkańców, wartość nieruchomości, zatrudnienie i jakość żywności.   @PJeśli miasto co roku osiąga zysk, jego wskaźniki powinny stale rosnąć, jeśli nic nie stoi im na przeszkodzie. Wysokie bezrobocie, niski poziom domostw, niskie zarobki i brak żywności obniży te notowania. Zaniechanie złożenia hołdu Królestwu również go obniży. Wskaźnik wzrośnie, jeśli w mieście jest kompleks świątyń lub karczma, ponieważ ludzie mają poczucie bogactwa. Ukończenie budowli również zwiększa wskaźnik dobrobytu. Gdy miasto kończy rok z długami lub stratą pieniędzy cierpi na tym ten wskaźnik. Jednak jeśli miasto straciło pieniądze z powodu dużych kosztów budowy, nie ma to wpływu na notowania, gdyż wydatki te rozwijają miasto.    @L@LKRÓLESTWO @PWskaźnik królestwa prezentuje Twoje relacje resztą Egiptu. Szybkie odpowiadanie na wszelkie prośby o pomoc i składanie corocznego hołdu zwiększa wskaźniki. Nieudane spełnienie próśb lub nie złożenie hołdu spowodowane długami zaszkodzi wskaźnikowi królestwa. Jeśli spadnie on zbyt nisko, zła reputacja miasta sprowokuje atak ze strony Faraona lub sąsiedniego miasta. @PNotowania państwa spadną też, jeśli @477rabusie&grobów skradną z pilnowanego grobowca @374zapasy&dla&zmarłego. Inni mieszkańcy Egiptu uznają wówczas, że nie okazujesz zmarłym należytego szacunku. @PEgipcjanie z uznaniem przyjmują natomiast starania na rzecz obrony grobowców przed złodziejami. Za schwytanie każdego rabusia notowania państwa odrobinę rosną. @L@LMONUMENTY @PWskaźnik monumentów określony jest przez rozmiar i rozmach budowli w mieście, jak i również przez długość trwania budowy. Jeśli ukończysz wszystkie budowle pamiętaj, by wysłać potrzebne datki pogrzebowe, a nie będziesz miał kłopotów z tym wskaźnikiem. @L@LWizyta u @23nadzorcy&wskaźników pokaże obecny stan notowań. Gdy klikniesz na wskaźnik, minister ocen doradzi Ci jak go poprawić."
        }
    }

    message_city_crime {
        id: 36
        
        size [30, 28]
        title { text: "Zbrodnia" }
        subtitle { text: "Koncepcja gry" }
        content {
            text: "@PZbrodnie rodzą się z biedy. Ludzie mogą być nieszczęśliwi z wielu powodów: braku żywności, niskich płac, wysokich podatków, wysokiego bezrobocia - ale ich nastrój musi być wyjątkowo zły, aby dokonała się zbrodnia. @PNajlepszy sposób zapobieżenia zbrodni, to dać ludziom powody do zadowolenia. Niezbędne jest dostarczanie towarów i usług. Możesz również zapobiec zbrodni poprzez rozmieszczenie w całym mieście @76sądów i @86policji. Obecność obu tych struktur zapobiega przestępczości. @PMimo Twych wysiłków, niektóre części miasta, a zwłaszcza obszary przemysłowe, mogą wydawać przestępców. Jeśli mają miejsce przestępstwa, posterunkowy z posterunku policji powinien zdławić je w zarodku. @PJeśli przestępca ucieknie posterunkowemu, będzie podążał wprost do miejsc, gdzie przechowuje się pieniądze. Nie rozróżni skarbca od Twojej prywatnej kiesy i może okraść oba źródła. Gdy skradnie złoto, na jakiś czas się uspokoi... ale nie na długo. @PEfektem fali przestępstw może być pojawienie się 477rabusiów&grobów, ale tylko jeśli w mieście pochowano któregoś z władców Egiptu i znajduje się tu jakiś grobowiec (piramida, mastaba, mauzoleum lub grobowiec królewski). Rabusie grobów szczególnie chętnie włamują się i plądrują skarby w grobowcach królewskich. @PNiekiedy chciwość ogarnia nawet najszczęśliwszych z mieszkańców. W kręgu przyjaciół rozmawiają podekscytowani o bogactwach składanych w grobowcach zamożnych zmarłych. Kiedy mieszkańcy nie potrafią się oprzeć pokusie łatwego wzbogacenia się, zostają rabusiami grobów i przestępczość rośnie! Ponieważ nie sposób zajrzeć w głąb ludzkiej duszy, nigdy nie wiadomo, kiedy do tego dojdzie i kiedy pojawi się fala przestępstw. Na szczęście, nad bezpieczeństwem grobowców czuwają jeszcze policjanci."
        }
    }

    message_fort_and_company {
        id: 37,
        
        size [30, 28]
        title {
            text: "Forty i kompanie",
        }
        content {
            text: "@PArmia miasta nazywa się batalionem. Każdy żołnierz w batalionie przypisany jest do kompanii, a każda kompania ma swój własny Fort. Miasto nie może mieć więcej niż 6 Fortów. Typy kompanii w Fortach to: @L@LPIECHOTA @PŻołnierze piechoty stanowią trzon każdej armii. Są specjalistami w walce wręcz i walczą na czele armii. Poruszają się ze średnią prędkością. Posiadają @88rekrutów uzbrojonych we włócznie. Nie możesz budować fortu piechoty jeśli miasto nie posiada kowala lub nie może importować broni. @L@LŁUCZNICY @PŁucznicy mogą atakować nieprzyjaciela z dalszej odległości, ale są bezużyteczni w bezpośrednim kontakcie z wrogiem; nie przetrwają walki wręcz. Poruszają się dużo wolniej od piechoty. Łucznicy sami wytwarzają swe łuki i strzały, możesz więc budować forty łuczników nawet jeśli miastu brakuje kowala. @L@LŻołnierze na Rydwanach @PNie ma nic bardziej przerażającego niż zobaczyć pędzące naprzód rydwany.  Rydwany są kluczem do złamania obrony przeciwnika, a po jej złamaniu do szybszego go pokonania. Każdy wojownik na rydwanie po opuszczeniu obozu rekrutów otrzymuje rydwan, pod warunkiem, że miasto posiada wytwórcę rydwanów i zapasy  drewna. @L@LŻołnierze wszystkich formacji wolą pozostawać w fortach, gdy nie walczą i pozostaną tam, dopóki nie rozkażesz im wyruszyć w pole. Zbyt długie przebywanie w polu osłabia ich morale.  @PForty nie potrzebują dostępu do dróg ani robotników. Mają zły wpływ na potrzeby, więc najlepiej jest je umieścić na obrzeżach miasta. @PSprawdź wprowadzenie @87Kompania&i&Rozkazy, a dowiesz się co potrafi żołnierz. Wprowadzenie @52Wojna też może być pomocne. @L@LDowiesz się więcej o starożytnych wojnach klikając @184tutaj."
        }
    }
    
    message_true_pyramid {
        id: 38,
        
        size [30, 28]
        title {
            text: "Prawdziwa Piramida",
        }
        content {
            text: "Prawdziwa Piramida posiada trzon z @95kamienia, a obudowę z wygładzonego i oszlifowanego @95piaskowca. Kamieniarze z @363cechu&kamieniarzy kładą kamień i wygładzają jego powierzchnię, podczas gdy stolarze z @363cechu&stolarzy budują rampy potrzebne do budowy wyższych kondygnacji piramidy. Gdy @4magazyn zgromadzi bloki kamienia, rolnicy ciągną sanie załadowane kamieniem na miejsce budowy, gdzie czekają już kamieniarze. @PPrawdziwa piramida ma rozmiary od małych, przez średnie, po wielkie. Możesz także budować kompleksy piramid i wielkie kompleksy piramid. @PPrzeczytaj wprowadzenia @370Budowle&i&Budowa, @373Nadzorca&i&Budowle i @369Budowa&i&Główny&Budowniczy. @L@LPiramidy są najsłynniejszą spuścizną starożytnego Egiptu. Kliknij @392tutaj, a dowiesz się więcej o piramidach i ich budowie."
        }
    }

    message_population_groth_and_sentiment {
        id: 39,
        
        size [30, 28]
        title {
            text: "Ludność : Przyrost i nastroje",
            pos [15, 5]
        }
        subtitle {
            text: "Koncepcja Gry",
        }
        content {
            text: "Imigranci chętnie przybywają do nowego miasta ciągnąc doń swój cały marny dorobek, z nadzieją na lepszą przyszłość. Z biegiem czasu, gdy miasto staje się coraz mocniejsze musi oferować więcej, aby przyciągnąć nowych przybyszy i sprawić, by zostali. Najlepszym na to sposobem jest zapewnienie im dobrego samopoczucia, co przejawi się w nastrojach. @PPierwszy krok do tego, by wprawić mieszkańców w dobry humor, to danie im podstawowych rzeczy: czystej wody, dobrej żywności i pracy. Zaspokoiwszy te potrzeby należy dostarczyć im usług, aby wzbogacić ich życie. Mieszkańcy nie będą do końca szczęśliwi bez dostępu do świątyń, rozrywek i dobrej opieki zdrowotnej. Im mieszkańcy stają się bardziej wyrafinowani, tym więcej myślą o luksusowych towarach i żądają dostępu do @50oświaty. Płacąc wysokie wynagrodzenie i nakładając rozsądne podatki również zaskarbisz sobie ich przychylność. Miasto powinno się rozwijać tak długo, jak długo zaspokajasz jego potrzeby. @PGdy nie uda Ci się sprostać potrzebom mieszkańców, możesz spodziewać się odpływu ludności. Emigracja może niekiedy stać się początkiem błędnego koła: emigranci uciekają, bo nie mogą sprzedać swych usług, lecz gdy uciekną zaczyna brakować rąk do pracy. Brak siły roboczej z kolei skazuje usługi na wymarcie. Powinieneś unikać za wszelką cenę spowodowania takiej sytuacji w mieście, która rozzłości większość ludzi. @PLudność rozrasta się lub kurczy jako wynik narodzin i śmierci. Sprawdź czy  minister spichlerzy często dogląda średniego wieku ludności. Gdy robotnicy osiągną określony wiek, odchodzą na emeryturę. Brak rąk do pracy może okazać się bardzo widoczny i wystąpi nagle, jeśli duża część ludności osiągnie wiek emerytalny. Jeśli zauważysz starzenie się populacji, to musisz przedsięwziąć środki przyciągające nowych, dużo młodszych przybyszów. @POprócz ucieczki z miasta, złe nastroje również powodują @36przestępstwo. @PJeśli musisz szybko poprawić nastroje w mieście, zorganizuj wielki  @51festiwal. Festiwal sprawia, że ludzie zapominają o problemach, a radość i beztroska wywołuje pozytywne uczucia. Festiwale są tylko chwilowym rozwiązaniem. Jeśli nie rozwiążesz problemów, które spowodowały kiepskie nastroje, mieszkańcy będą czuli się coraz gorzej. @PJeśli sprawnie zaspokajasz potrzeby miasta oraz dbasz o mieszkańców i ich potrzeby, niektórzy mieszkańcy wkrótce staną się @41pisarzami. Inne tematy związane z nastrojami w mieście to @35Wskaźniki, @56Domostwo i @43Zatrudnienie. @L@LDowiesz się więcej o starożytnym Egipcie i wzroście jego ludności klikając @167tutaj. Dowiesz się również więcej o różnych imigrantach przybywających do starożytnego Egiptu klikając@388tutaj."
        }
    }
    
    message_game_concept_workers {
        id: 40,
        
        size [30, 28]
        title { text: "Robotnicy" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "Robotnicy są solą ziemi w mieście. Ich wysiłki sprawiają, że masz towary i usługi, które pragnie zdobyć każdy obywatel. Dostarczanie ich tym prostym ludziom powinno być Twoim nadrzędnym celem. Bez nich miasto nie może przetrwać. @PGdy konstruujesz nowe budynki, to robotnicy wysyłają swojego wysłannika w poszukiwaniu pracy. Jeśli znajdą ją w zasięgu swego domostwa, i jeśli miasto ma zbyt mało robotników, to budowniczowie mają dostęp do siły roboczej. @PPodczas gdy robotnicy nie narzekają bardzo na swój los (no, może nie aż tak bardzo), mają swoje cele i aspiracje. Marzą o tym, by pewnego dnia zostać @41pisarzami."
        }
    }

    message_game_concept_scribes {
        id: 41,
        
        size [30, 28]
        title { text: "Pisarze" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "@40Robotnicy, którzy ciężka pracą zarabiają na życie i odkładają pieniądze staja się w końcu pisarzami.   @PPisarze są bardzo bogaci i nie wykonują prac fizycznych. Mieszkają w wielkich domach, otoczeni są luksusem i poświęcają swoje dni poszukiwaniu wiedzy. Wymagają wyższego poziomu usług niż robotnicy, ale również płacą wyższe podatki.  @PPonieważ ich podatki są wysokie, posiadanie dużej liczby pisarzy w mieście może być korzystne dla skarbca. Jeśli masz ich jednak zbyt wielu, to miasto nie przetrwa. Prędzej doczekaliby upadku miasta niźli chwycili za narzędzia do pracy fizycznej. Skrybowie chcą dużo jeść, pić i bawić się. @PJeśli nie uda Ci się zachować wysokiego poziom usług, pisarze w końcu powrócą do klasy robotników. To największe nieszczęście jakie może ich spotkać. Mimo, że miasto zyska robotników, to straci duże źródło dochodów, a jego wskaźnik dobrobytu spadnie. @L@L@387Pisarze byli jedną z kilku bogatych klas w starożytnym @168społeczeństwie Egiptu. Sprawdź linki i dowiedz się więcej."
        }
    }

    message_game_concept_walkers {
        id: 42,
        
        size [30, 28]
        title {
            text: "Wędrowcy",
        }
        content {
            text: "Niemal wszyscy ludzie poruszający się po mieście mają jakiś cel. Niektórzy noszą towary, inni dostarczają usługi do domów i budynków, jeszcze inni przybywają lub odjeżdżają z miasta. Tylko niewielu z elity posiada ten luksus, aby chodzić po mieście bez celu. @PWędrowców można podzielić na dwie grupy: wędrowcy podążający w jakimś określanym celu i wędrowcy bez celu. Zachowują się oni różnie. @L@LWędrowcy podążający w określanym celu @PWędrowcy podążający w określanym celu używając map miasta i jego dróg, wyznaczają sobie najkrótszy szlak do celu. Przykłady wędrowców podążających w określanym celu to kupcy bazarowi, emigranci, przybysze i przewoźnicy. @L@LWędrowcy przemierzający miasto.  @LPrzemierzający miasto wędrowcy przynoszą korzyści mieszkańcom, gdy przechodzą o dwie odległości od domostw. Niektórzy także dostarczają usługi w mieście.   @PWędrowcy zostawiają domy bez specjalnego celu. Mogą zmienić nagle kierunek swojej wędrówki. Mogą być w tym nieprzewidywalni. @PZa każdym razem Wędrowcy dochodząc do skrzyżowań dróg muszą zdecydować, w którą stronę skręcić. Za każdym razem podejmują inne decyzje, więc domy, obok których przechodzili mogą nie być odwiedzane przez dłuższy czas.   @PNajlepszy sposób na skorzystanie z ich wizyt to dobre zaplanowanie miasta. Ponieważ skrzyżowania dają im zbyt dużą swobodę wyboru, zmniejszenie ich ilości do minimum daje Ci większą kontrolę nad ich decyzjami. @P@358Słupki są innym dobrym narzędziem pomagającym kontrolować poczynania wędrowców. Gdy wędrowiec napotyka na Blokadę drogi zawraca. Wędrowcy podążający w określanym celu ignorują Słupki. @Przykłady Wędrowców bez celu to bazarowi sprzedawcy, roznosiciele wody, kapłani i lekarze. @L@LNiektórzy wędrowcy bez celu zachowują się jak wędrowcy podążający w określonym celu, jeśli tylko sprzyjają temu okoliczności. Na przykład, strażnicy ognia podążający, aby rozpalić ogień lub stróże miejscy śpieszący, aby bronić miasto zachowują się jak wędrowcy z celem. @PWędrowcy bez celu mają ograniczony dzień pracy. Ich patrole trwają przez jakiś czas, po czym znikają oni z ulic, a na ich miejsce zostaje wysłany ktoś nowy. Jeśli brakuje budowniczych zazwyczaj brakuje też i wędrowców.   @PWędrowcy podążający w określanym celu pracują dopóki ich zadanie nie zostanie wykonane, nawet jeśli mieliby przejść miasto wzdłuż i wszerz.   @PWędrowcy mają ograniczony dzień pracy. Pokonanie drogi do miejsca przeznaczenia skraca ich faktyczny czas pracy. Jest to najbardziej zauważalne w przypadku artystów - gdy ich czas dojścia do sceny jest długi, ich przedstawienie skraca się."
        }
    }

    message_employment_unemployment {
        id: 43,
        
        size [30, 28]
        title { text: "Zatrudnienie i bezrobocie" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "Blisko wszelkich budynków w mieście kręcą się robotnicy. Miasto nie może istnieć bez siły roboczej. @PGdy po raz pierwszy zaczynasz budować i potrzebujesz siły roboczej, to patrole rekrutujące przechadzają się ulicami w poszukiwaniu chętnych do pracy. Jeśli idą koło domostw i jeśli miasto posiada nadwyżkę robotników, wtedy misja jest skuteczna i budowa, która wysłała patrol będzie miała pracowników. @PSzukanie siły roboczej nie jest łatwe. Jeszcze trudniejszym zadaniem jest utrzymanie właściwej równowagi pomiędzy dostępnymi robotnikami, a robotami do wykonania. W idealnej sytuacji miasto miałoby dokładnie równą liczbę pracowników i etatów, jednak to zdarza się rzadko. Miasto zazwyczaj posiada zbyt wielu robotników i nie dość pracy lub zbyt wiele pracy i brak siły roboczej. @PBezrobocie nie sprzyja miastu. Bezrobotni robotnicy są znudzeni i sfrustrowani, a przez to mogą stać się złośliwi, co obniża @39wskaźniki nastrojów. Mogą oni nawet dokonywać @36zbrodni. Najlepszy sposób walki z bezrobociem to stworzenie miejsc pracy. Ogólnie mówiąc, nie zaszkodzi miastu posiadanie większej ilości towarów i usług. Kilka farm więcej, więcej przybytków rozrywki, nowe szkoły, biblioteki i świątynie - na tym miasto może tylko skorzystać. Zredukowawszy bezrobocie poprawisz wskaźnik dobrobytu i kultury miasta. @PInnym - chociaż mniej humanitarnym sposobem redukcji bezrobocia jest zmniejszenie ludności miasta. Możesz to zrobić przez zniszczenie domów, co będzie sprzyjać emigracji. To też może mieć pozytywny efekt na miasto. Jeśli zniszczysz domostwa o niskim poziomie, to całkowita wartość domostw miasta wzrośnie. Ten wzrost może dać dobry rezultat w wyższych wskaźnikach dobrobytu. @PInne problemy, które czyhają na Ciebie, to brak siły roboczej lub zbyt wielki rozmach prac w stosunku do dostępnej siły roboczej. Idealnym rozwiązaniem jest przyciągnięcie imigrantów. Budowa nowych domostw zachęca te już istniejące do rozwoju w większe struktury. Upewnij się, że @39nastroje&w&mieście są wysokie. Płaca wyższa od średniej egipskiej lub obniżenie podatków może również przyciągnąć imigrantów. @POczekując napływu imigrantów mających podjąć dostępne prace, współpracuj z @24ministrem&handlu i @20ministrem&pracy. Odwiedź ministra handlu i zamknij  przemysł na krótki okres, jeśli zachodzi taka potrzeba. To uwolni część siły roboczej i skieruje ją w inne miejsce. Jeśli nie chcesz zamykać całego przemysłu, możesz zniszczyć jedynie niektóre budynki przemysłowe.   @PPorozmawiaj z ministrem pracy o ustaleniu pierwszeństwa robót. Wykonanie głównych prac ma zawsze priorytet, jako że zapewnia podstawy egzystencji. @PMniej ortodoksyjnym sposobem na zmniejszenie braków siły roboczej jest zachęcanie @41pisarzy do tego, aby stali się na powrót @40robotnikami. Zrujnujesz tym wskaźnik dobrobytu i zmniejszysz przychody z podatków, ale kosztem bogactwa, marzeń i nadziei mieszkańców wzrośnie siła robocza! @PChociaż pozostawanie bez pracy jest stresujące, niemniej niewielkie bezrobocie jest dobrym czynnikiem do rozwoju miasta, ponieważ daje chętną do pracy siłę roboczą przy nowych budowach. Bezrobocie większe niż 5 procent stwarza już problemy."
        }
    }
    
    message_drinking_water {
        id: 44,
        
        size [30, 28]
        title { text: "Woda pitna" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "Jedną z najważniejszych potrzeb, którą należy zaspokoić jest dostęp do czystej wody pitnej. Domostwa nie mogą się rozwijać bez wody. @P@62Studnie i @61źródła&wody dostarczają mieszkańcom wodę pitną. Studnie są podstawowymi punktami czerpania wody. Mogą być akceptowane przez mieszkańców, gdy miasto jest nowe, lecz wraz z jego rozwojem same studnie przestaną ludzi satysfakcjonować i będą żądać również dostaw wody ze źródeł. @PWoda z dostaw daje zatrudnienie roznosicielom wody. Dom będzie posiadał dostęp do czystej wody, gdy takowy przejdzie koło niego. Czuwaj bacznie nad nosiwodami: @42wędrowcy bez celu prawie nigdy nie idą dwukrotnie tym samym szlakiem. Domy, które miały dostęp do czystej wody mogą ją stracić, zwłaszcza jeśli zmienisz pobliską sieć dróg. @PJeśli @56atrakcyjność danej okolicy będzie odpowiednio wysoka, robotnicy pracujący przy źródle wody dokonają jego modernizacji. To sprawi, że nosiwody będą krążyć po okolicy z większą częstotliwością. @PZarówno studnie jak i źródła wody mogą występować jedynie na ziemiach posiadających wody gruntowe, widoczne dzięki porastającej je trawie. @L@LPrzeczytaj wprowadzenie do @53Zdrowia, aby uzyskać więcej informacji na temat korzystania z wody pitnej."
        }
    }

    message_tutorial_food_and_farming {
        id: 45,
        
        size [30, 28]
        title { text: "Żywność i uprawa roli" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "Droga do serc mieszkańców wiedzie przez ich żołądki. Im więcej zapewnisz różnorodnej żywności, tym bardziej wzmocni to @39nastroje i @53zdrowie&miasta.  @PIstnieje wiele rodzajów żywności i farm, na których się ją uprawia, w tym farm @89zboża, @90owoców&granatu, @90grochu, @90sałaty i @90fig. Są również dwa typy uprawy roli: uprawa roli na terenach wylewowych i uprawa roli polowa. Oba sposoby wymagają dostępu do dróg i siły roboczej, ale tutaj kończą się ich podobieństwa. Uprawa roli nie jest wyłącznym źródłem żywności. @360Myślistwo, @84rybołówstwo i @360farmy&hodowlane - to wszystko przyczynia się do uzupełnienia Spichlerza. @L@LUprawa na terenach zalewowych @LAby zrozumieć ten sposób uprawiania roli musisz najpierw zrozumieć fazy Nilu. Każdego roku, zazwyczaj pomiędzy czerwcem a wrześniem, Nil wylewa. Ziemie wokół rzeki są całkowicie zalane i nic nie może być tam umieszczone. Po kilku miesiącach Nil zaczyna ustępować pozostawiając żyzny osad, który nawozi glebę. Gdy ziemia na powrót wynurza się z wody możesz na niej zakładać farmy. @PNil nie wylewa o tych samych porach co roku. Niektóre wylewy są lepsze niż inne. Kapłani używają pomiarów stanu wody w Nilu do oceny długości i wielkości zbliżającego się wylewu, po czym zdają raport @31premierowi. Oddaj należną cześć @350Ozyrysowi, bogu Rolnictwa i Nilu, gdyż może on pomóc Ci w zapewnieniu pomyślnych wylewów. @PPoza okresem wylewu na terenach wylewowych możesz budować farmy. Po zbudowaniu farmy widać tylko pola bez budynków, gdyż powódź niszczy na swojej drodze budynki i wszelkie inne przeszkody. Przypisani do pól rolnicy nie mogą budować domów na terenach wylewowych, ale potrzebują miejsca do zamieszkania. Najlepiej służą temu @8obozy pracy. Miejsca na obozy pracy są blisko farmy. Stamtąd wysyłani są robotnicy na farmy, aby siali i zbierali zboże. Farmy stoją ugorem, gdy nie ma w pobliżu obozu pracy. @PNajlepszy okres na budowanie farm przypada zaraz po wylewie. Najdłużej korzysta się wtedy z sezonu wegetacyjnego, który potrwa aż do następnego wylewu i zapewni Ci największe plony. Założone później farmy zbiorą mniejsze plony. @PInnym czynnikiem, który musisz rozważyć przy zakładaniu farm jest płodność ziemi. Im ciemniejsza jest ziemia i bujniejsza trawa, tym bardziej jest żyzna. Zazwyczaj najbardziej żyzne są ziemie położone najbliżej rzeki. Im dalej od niej, tym są mniej żyzne. Farmy znajdujące się najbliżej rzeki wydadzą najlepsze plony. Możesz budować konały irygacyjne, aby nawodnić oddalone od rzeki pola, tym samym zwiększając płodność ziemi w przypadku niewielkiego wylewu. @PW związku z rytmem Nilu, farmy mogą dać tylko jeden plon w roku. Przetrwanie miasta może zależeć od tego, czy masz wystarczającą ilość rąk do pracy i dużo miejsca w spichlerzach. @L@LPolowa uprawa ziemi  @L@PZiemie na terenach wylewowych nie są jedynymi płodnymi ziemiami, choć stanowią lwią część areału. Farmy mogą znajdować się też na polach oznaczanych żółtymi kępami. Im gęstsze są kępy, tym bardziej płodne są ziemie, co z kolei zapowiada dobre zbiory. Takie farmy nie potrzebują rolników z obozów pracy. Ponieważ ziemie te nie są zalewane, farmy mogą być uprawione przez cały rok. Jednak są one mniej żyzne od farm na terenach wylewowych i dają mniejsze plony. Farmy polowe powinny zawsze korzystać z kanałów irygacyjnych. @L@LMyślistwo i rybołóstwo @L@PMyśliwi i rybacy korzystają z dóbr Egiptu. Zarówno jedni jak i drudzy wyruszają na łowy, przynoszą zdobycz i przygotowują żywność. @PMyśliwi na łowy wyruszają ze swoich chat myśliwskich. Polują na stada strusi, kurki wodne lub stada antylop. Jeśli zauważysz jakieś zwierzęta wokół miasta, ustaw tam chatę myśliwego. @PRybacy zbierają się przy przystani i wymieniają się opowieściami o 'tej największej rybie, która się urwała'. Przystanie oczywiście są umieszczane nad wodą, a rybacy potrzebują stoczni do budowy łodzi. @PNie każde miasto jest w stanie wspomagać się myślistwem czy rybołówstwem. Jeśli zauważysz ryby skaczące nad wodą, oznacza to, że miasto może mieć przemysł oparty na połowie ryb. Z kolei jeśli zauważysz strusie, drób lub antylopy, to miasto będzie zaopatrywane w mięso dzikich zwierząt. @PRozmiary stada i ilość zwierzyny jest ograniczona.  Myślistwo i Rybołówstwo może dostarczać małe ilości żywności dla małej populacji, lecz wielka populacja nie może przetrwać na rybach i dziczyźnie. @L@LFarmy Hodowlane @L@PFarmy Bydła są doskonałym źródłem dodatkowego mięsa. Mogą one być umieszczane na różnych typach ziem, nie tylko na płodnych, bo te lepiej jest zachować na inne cele. Bydło żywi się trawą i ubocznymi produktami uprawy roli. Liczbę farm bydła w mieście ogranicza dostępność trawy.  @L@LDystrybucja żywności @L@P@3Spichlerze i @2bazary są pośrednikami pomiędzy producentami żywności i  miastem. Spichlerze przechowują żywność przeznaczaną do konsumpcji, a bazary rozprowadzają ją wśród mieszkańców.   @PPrzewoźnicy przenoszą gotowy produkt od producenta do spichlerza. Kupcy podążają do spichlerzy aby kupić żywność i dostarczyć ją klientom. Mogą oni przenosić wiele rodzajów żywności za jednym razem. Po powrocie kupca na bazar towar przejmuje sprzedawca, który przechadzając się po okolicy dostarcza żywność ludności. @PWażne jest, aby posiadać dużą ilość spichlerzy i bazarów. Jeśli wszystkie spichlerze są pełne, przewoźnik może złożyć żywność w @4magazynie, jeśli ten dostał polecenie jej przyjęcia. Kupcy bazarowi biorą większą część żywności ze Spichlerzy. @PRozmieszczenie bazarów i spichlerzy może okazać się niełatwe. Spichlerze powinny znajdować się blisko producenta żywności, aby przewoźnicy nie musieli daleko podróżować. Bazary powinny z kolei znajdować się blisko spichlerzy, by kupcy mogli zaopatrywać je na bieżąco. Bazary powinny leżeć blisko domów, które zaopatrują. Wszystkie te struktury nie lubią zbytnio swego sąsiedztwa, więc musisz iść na kompromis. @PRozwój miasta zmusi Cię do budowania spichlerzy dalej od producentów żywności. Użyj specjalnych rozkazów spichlerza, aby się upewnić, czy otrzymuje żywność. @L@LImport żywności @L@PNiektóre miasta nie są w stanie produkować tyle żywności, aby się wyżywić, muszą więc importować żywność z innych miast. Importowana żywność jest najpierw dostarczana do magazynów, skąd kupcy bazarowi mogą ją odebrać i przenieść na bazar. @L@LO historii żywności w starożytnym Egipcie dowiesz się klikając @150tutaj. Chcąc dowiedzieć się czegoś o wylewach Nilu kliknij @157tutaj."
        }
    }

    message_game_concept_industry {
        id: 46
        
        size [30, 28]
        title { text: "Przemysł" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "Przemysł zatrudnia najwięcej osób w mieście. Mieszkańcy używają niektórych produktów przemysłowych, aby ułatwić sobie życie. Niektóre artykuły mogą być sprzedawane z zyskiem.   @PMiasto może posiadać wiele gałęzi przemysłu. Wszystkie one mają pewne cechy. Wszystkie potrzebują siły roboczej. Nie są wydajne, jeśli nie zatrudniają wystarczającej ilości osób lub jeśli dostawca boryka się z takimi problemami. Wszystkie gałęzie przemysłu potrzebują dostępu do dróg. @PNiektóre działy przemysłu produkują surowce, które mogą być przetwarzane w produkty końcowe. Przemysł ten to @92kopalnie: @361kamieni&szlachetnych, @93miedzi, @94miejsca&wycinki&drewna i @94zbieracze&trzciny. @91Farmy&jęczmienia i @91lnu również produkują surowce dla przemysłu. @89Farmy&zboża, oprócz produkcji żywności, zajmują się również produkcją słomy. Każdy producent surowców wytwarza dość na wyprodukowanie dwóch produktów końcowych. Surowce mogą być wymienione, ale nie osiągają tak wysokiej ceny jak produkty końcowe. @PPrzemysł przetwarzający surowce w inne produkty (niekiedy nazywany 'nakładczym') to @96browary, @99jubilerzy, @60tkalnie, @97wytwórcy&papirusu, @1garncarze, @364cegielnie, @98kuźnie i @98wytwórcy&rydwanów. Ich produkty mogą być sprzedawane przez miasto z zyskiem. @P@95Kamieniołomy i @93kopalnie&złota są w innym sektorze przemysłu, ponieważ ich surowce są jednocześnie produktem końcowym. @82Stocznie produkują końcowe produkty (statki) z surowca (drewno), ale statki nie mogą być sprzedawane na wolnym rynku. @PPrzewoźnik przynosi towary tym, którzy ich potrzebują. Przewoźnik zatrudniany przez producenta zawsze najpierw przenosi ładunek do najbliższego potrzebującego materiału warsztatu. Jeśli żaden sektor przemysłu nie domaga się surowca, dostawca podąża do @4magazynu, który ma miejsce na przechowanie towarów. Jeśli magazyny nie są zainteresowane, dostawca robi sobie przerwę i czeka na wolne miejsce. Jedynie przewoźnicy z kopalni złota i ciągnący sanie w kamieniołomie zachowują się inaczej. Przewoźnik złota przynosi złoto tylko do pałacu, nigdy do magazynu. Ponieważ kamień nie może być przetwarzany w kamieniołomie, pociągowi zawsze przynoszą materiał do magazynu. @PNiektóre budynki w miastach potrzebują towarów przemysłowych, aby móc sprawnie funkcjonować. Są to @70biblioteka, @68szkoła, @74karczma, @88centrum&rekrutacji, @66kostnica i @364cech&stolarzy. Dostawca stara się dostarczyć towary do tych budynków. Jeśli nie są one dostępne, przynosi produkty końcowe do magazynu lub czeka, aż zwolni się miejsce. Przewoźnicy często odpoczywają, ponieważ biorą wynagrodzenie nawet jeśli nic nie robią oczekując w kolejce.  @PAby skontrolować, czy przemysł nie ma jakiś problemów użyj nakładki @18Problemy. Pokazuje ona, które budynki przemysłowe nie pracują właściwie i z jakich powodów. @PKliknij prawym przyciskiem myszy na budowlę, aby zobaczyć jej obecny stan. Dowiesz się o zatrudnieniu i cyklach produkcyjnych. Jeśli są tam jakieś problemy, panel poinformuje Cię o nich.   @L@LKliknij @151tutaj, aby bliżej poznać historię przemysłu w starożytnym Egipcie."
        }
    }

    message_game_concept_trade {
        id: 47,
        
        size [30, 28]
        title {
            text: "Handel",
        }
        subtitle {
            text: "Koncepcja Gry",
        }
        content {
            text: "Żadne miasto nie jest całkowicie samowystarczalne. Handel dostarcza miastu tych produktów, których nie może ono samo wytworzyć. Eksport towarów przynosi duże zyski- często większe, niż miasto może osiągnąć z podatków. Ważne jest, aby miasto zaczęło handlować jak najwcześniej, aby zaspokoić swoje podstawowe potrzeby. @P@32Mapa świata pokazuje miasta, które będą z Tobą handlować. Nad chętnymi do wymiany miastami powiewa flaga. Kliknij na miasto, a dowiesz się jakie produkty kupuje i sprzedaje. Otrzymasz również listę ile miasto jest w stanie kupić lub sprzedać w ciągu roku. Te wyliczenia mogą się wahać w zależności od popytu i podaży, a także zawirowań politycznych.  @PKliknij na temat 'Otwórz szlak handlowy', aby zainicjować handel. Otwarcie szlaku handlowego może być kosztowne, ale już niedługo się zwróci. @PGdy otwierasz szlak handlowy, odwiedź @24ministra&handlu, aby ustalić zasady wymiany. Kliknij na 'Pokaż ceny', aby zobaczyć za ile dany produkt może być kupiony lub sprzedany. Sprawdzisz, które produkty możesz sprzedać korzystnie, a które kupić taniej od kosztów ich wytworzenia u siebie w mieście. Różnica w cenie pokryje wydatki handlarzy przybywających do miasta. @L@LIMPORT @PAby importować towar, kliknij na produkt którego Ci brak. Po wybraniu  przedmiotu masz dwie możliwości wyboru. Możesz sam zdecydować ile tego towaru chciałbyś kupić i poinstruować ministra handlu, aby zakupił tę ilość. Możesz również pozwolić ministrowi handlu zdecydować za Ciebie ile produktu zakupić. Minister handlu będzie importował dany przedmiot tak długo, póki zapasy w mieście będą poniżej danego poziomu lub dopóki partnerzy handlowi nie przekroczą swojego limitu.  @PImport może okazać się dość drogi, więc należy bardzo dokładnie nadzorować @4magazyny. Jeśli zauważysz, że są pełne poszczególnych dóbr, zaoszczędź pieniędzy i przerwij import do wyczerpania zapasów. Import surowca jest tańszy niż import produktu końcowego. Na dłuższą metę miasto zaoszczędzi pieniędzy jeśli ma wytwórcę, który zamieni surowce w produkty końcowe. @PNiektóre towary potrzebne miastu można tylko sprowadzić z innych miast. Należy do nich biały marmur niezbędny jako budulec oraz oliwa do @473lamp. Import luksusowych towarów jest też konieczny, by @56domy&mieszkalne w mieście mogły osiągnąć najwyższy poziom rozwoju. @L@LEKSPORT @PChcąc eksportować dany produkt, kliknij na niego. Zdecyduj sam ile miasto może sprzedać lub pozwól ministrowi handlu podjąć tę decyzję. Nadwyżka może być eksportowana aż do wielkości wcześniej ustalonego limitu. Pamiętaj, że niektóre towary eksportowane przez miasto są również pożądane przez jego mieszkańców. Upewnij się, że masz dość zapasów dla mieszkańców. Sprawdź, czy na bazarach i w domostwach mieszkańców są towary, którymi handlujesz. Upewnij się również, że budynki potrzebujące produktów końcowych mają zapasy. Jeśli domostwo i inne budynki mają kłopoty w zdobyciu towarów, miasto prawdopodobnie eksportuje zbyt dużo. @PNiekiedy miasto może eksportować lub importować ten sam produkt. Możesz dokonywać takich transakcji, aby zapewnić sobie większą elastyczność w planowaniu przemysłu. Jeśli chcesz zwiększyć dochód miasta, zachęcaj przemysł do produkcji i eksportu. Jeśli chcesz wykorzystać siłę roboczą w mieście w inny sposób możesz importować większość produktów. Miasto nie może nigdy jednocześnie importować i eksportować tego samego produktu oraz nie może czerpać korzyści z odsprzedaży innym miastom importowanych towarów. Import surowców i eksport produktów końcowych jest bardzo często niezmiernie opłacalny. @PKupcy przybywają do miasta wozami lub statkami. Możesz handlować z nimi wszystkimi i zapełnić sobie magazyny. Potrzebujesz również @83przystani jeśli prowadzisz handel z barkami handlowymi. Statki handlowe dokonują wszystkich transakcji przy przystani i gdy przybędą, przewoźnicy sprowadzą potrzebne towary z magazynów."
        }
    }
    
    message_game_concept_money {
        id: 48,
        
        size [30, 28]
        title {
            text: "Pieniądze",
        }
        subtitle {
            text: "Koncepcja Gry",
        }
        content {
            text: "Bez pieniędzy nie zbudujesz miasta, a zawartość jego skarbca dobrze pokazuje, jak mu się powodzi.  Miasto zarabia, nakładając podatki, eksportując towary, otrzymując dary i – jeśli ma taką możliwość – wydobywając złoto.  Te dość oczywiste sprawy omówiono pod koniec tego hasła.  Najpierw jednak warto poznać tajniki zarządzania pieniędzmi.  @L@LDług @LGdy twój skarbiec po raz pierwszy zaświeci pustkami, inni egipscy przywódcy mogą przysłać ci w darze dodatkowe debeny na ratunek.  Nie wiąże się to z żadną karą i nikt nie oczekuje zwrotu.  Potraktuj to jednak jako ostrzeżenie, że twoje miasto musi przestać szastać pieniędzmi. @PJeśli wydasz wszystkie środki ratunkowe albo takiego daru nie dostaniesz, skarbiec może się zadłużyć do 5000 debenów.  Żółte liczby oznaczają, że miasto ma dług. @PBardzo krótkich, sporadycznych wypadów w zadłużenie często nie da się uniknąć i nie zaszkodzą ci, jeśli szybko przywrócisz dodatnie saldo.  Długotrwałe zadłużenie może cię kosztować przegraną. @L@LSkutki zadłużenia @LZa każdy miesiąc z deficytem w skarbcu płacisz odsetki, które są automatycznie doliczane do długu.  Im większe zadłużenie, tym wyższe odsetki i tym szybciej dług rośnie.   @PIlekroć miasto kończy rok kalendarzowy z długiem, nie możesz zapłacić rocznej daniny (patrz niżej).  Niezapłacona danina nie kosztuje cię pieniędzy, ale nieco obniża twoją @35ocenę&królestwa.  Skutek jest gorszy, gdy zalegasz z daniną przez kolejne lata. @PJeśli przez 12 miesięcy od pierwszego zadłużenia nie osiągniesz (choćby na chwilę) dodatniego salda w skarbcu, ocena królestwa ucierpi, bo inni egipscy przywódcy stracą wiarę w twoje zdolności rządzenia.  Kara w pierwszą „rocznicę długu”, choć bolesna, raczej nie wyrządzi niepowetowanej szkody.  Jeśli w drugą rocznicę nadal nie będzie dodatniego salda, ocena królestwa mocno spadnie, a w następnych latach będzie jeszcze gorzej.   @L@LJak wyjść z długów @LDług to niewątpliwie poważny problem i jeśli nie da się go uniknąć, trzeba go spłacić jak najszybciej.  Sposoby zdobywania pieniędzy opisano niżej, ale nie wydawaj też ograniczonego kredytu na nic, co ostatecznie nie przyniesie zysku.  Biura poborców podatkowych, przemysł wytwarzający towary na eksport i nowe szlaki handlowe z miastami, które kupią twoje produkty, to zwykle rozsądne wydatki.  @L@LRoczna danina @LNa koniec roku twoje miasto musi zapłacić Królestwu „podatek”, zwany daniną.  Jej wysokość zależy od zamożności miasta: na początku jest całkiem niewielka i rośnie wraz z liczbą ludności i bogactwem.  Odwiedź swojego @30ministra&finansów, aby sprawdzić, ile płacisz. @PJeśli kończysz rok z debenami w skarbcu, danina jest opłacana automatycznie.  Nigdy nie płacisz jej samodzielnie.  Jeśli jednak kończysz rok z długiem, miasto nie może jej zapłacić i @35ocena&królestwa spada.  Kara za jeden rok bez daniny nie jest dotkliwa, ale w drugim roku z rzędu rośnie, a potem jeszcze bardziej.  Odzwierciedla to pogarszającą się wśród twoich rodaków opinię o tobie jako kiepskim zarządcy finansów.  @L@LPodatki @LPodatkami mieszkańcy płacą za wszystkie usługi, które zapewnia im miasto. Nie będą narzekać, dopóki stawka jest rozsądna. Początkowa stawka 9 procent to dobry punkt odniesienia, ale w każdej chwili możesz ją podnieść lub obniżyć. Aby ją zmienić, odwiedź ministra finansów albo kliknij pałac prawym przyciskiem myszy. Obniżka zjednuje ci radość i wdzięczność ludzi. Podwyżka wywołuje skargi i może doprowadzić do masowej ucieczki mieszkańców z miasta. @PCzasem podwyżka podatków bywa konieczna. Jeśli widzisz, że miasto zaraz popadnie w długi, możesz podnieść stawkę, by złagodzić problem. Lepiej jednak znajdź inne, trwałe rozwiązanie kłopotów finansowych. Wysoka stawka może szybko pogorszyć @39nastroje&w&mieście. @PChoć mieszkańcy nie mają nic przeciwko płaceniu podatków, sami z siebie nie oddadzą części dochodów. Aby je ściągać, miasto musi mieć @77pałac. Potem buduj @80biura&poborców&podatkowych, by faktycznie pobierać podatek. @PMinister finansów wie, jaki odsetek ludności jest objęty podatkiem i jakie wpływy przepadły z braku poborców. Użyj @18nakładki&podatków, aby sprawdzić, czy jakaś część miasta nie wykręca się zbyt łatwo. Pilnuj też, by podatki w mieście pobierano sprawiedliwie.  Jeśli część mieszkańców płaci wysoką stawkę, a reszta nie płaci wcale, @39nastroje&w&mieście gwałtownie się pogorszą i może wybuchnąć @36przestępczość. @L@LHandel @LPieniądze z eksportu będą prawdopodobnie głównym źródłem dochodów miasta. Jak najszybciej otwieraj szlaki handlowe. Koniecznie musisz rozumieć, jak eksportować towary, więc jeśli sprawia ci to kłopot, przeczytaj o @47handlu. @L@LWydobycie złota @LNiektóre miasta mogą same wytwarzać pieniądze. Złoto przetapia się na debeny, podstawową walutę Egiptu. Jeśli w skalnej wychodni widzisz bryłki metalu, być może da się tam zbudować @93kopalnię&złota. Nie ciesz się jednak przedwcześnie; ruda może się okazać @93miedzią, która sama w sobie jest bardzo cenna, ale zwykle mniej pożądana niż złoto. Aby sprawdzić, jaki szlachetny metal może wydobywać twoje miasto, kliknij przycisk przemysłu na panelu sterowania, a potem surowce.  @PKopalnie złota działają jak inne @46gałęzie&przemysłu, ale ich urobek trafia wyłącznie do pałacu, gdzie zamienia się w debeny, a nigdy do magazynu. @L@LOszczędności rodowe i pensja @LPodobnie jak miasto, ty także możesz zarabiać. Otrzymujesz zapłatę za przewodzenie miastu i możesz pobierać pensję, gdy tylko zbudujesz sobie @78rezydencję. Wypłaca się ją z miejskiego skarbca, a jej wysokość odpowiada twojemu doświadczeniu. Możesz zmienić swoje wynagrodzenie, ale jeśli będziesz płacić sobie znacznie więcej, niż zasługujesz, twoja @35ocena&królestwa może runąć. Możesz też płacić sobie mniej albo wcale, co robi na ludziach wrażenie i pomaga ocenie królestwa. Gdy miasto ma kłopoty finansowe, rezygnacja z pensji to dobry sposób na cięcie kosztów. @POszczędności rodowe możesz w każdej chwili przekazać do skarbca miasta – to dobry sposób, by spłacić dług lub mu zapobiec.  Nigdy jednak nie możesz przelać pieniędzy ze skarbca na konto rodu.  To byłaby defraudacja! @PZ oszczędności rodowych możesz też kupić „dar dla Egiptu”.  Takie datki dla ludu Egiptu lub, według uznania twojego ministra, dla innych egipskich przywódców od razu nieznacznie poprawiają ocenę królestwa.  Uważaj jednak z tym fortelem.  Gdy raz zaczniesz rozdawać dary, obdarowani będą ich oczekiwać, zwłaszcza jeśli dostawali je regularnie.  Ich wstrzymanie może wręcz zaszkodzić twojej ocenie. @PWięcej o oszczędnościach osobistych dowiesz się z hasła @22Doradca&polityczny."
        }
    }

    message_game_concept_entertainment {
        id: 49,
        
        size [30, 28]
        title {
            text: "Rozrywka",
        }
        subtitle {
            text: "Koncepcja Gry",
        }
        content {
            text: "'Ciągła praca, brak zabawy z Imhotepa robi babę'. Zapewnienie mieszkańcom rozrywki zadowoli ich i rozweseli miasto. @P@71BStragany, @72sceny&dla&zespołów, @73pawilony i @74karczmy dostarczą mieszkańcom rozrywki. W nowym mieście mieszkańcy są zadowoleni z wszelkich imprez. Wraz z rozwojem miasta będą oni oczekiwać coraz to nowszych rozrywek. @28Minister&rozrywki pomoże Ci ocenić potrzeby i gusty mieszkańców. @PWiększość artystów musi uczyć się rzemiosła i sztuki w @75szkole. Żonglerze uczęszczają do szkoły żonglowania, muzycy uczą się w konserwatoriach, tancerze w szkołach tańca. Gdy są już wystarczająco sprawni mogą ruszać w drogę i zabawiać gawiedź. @PMieszkańcy zorientują się, że mają dostęp do rozrywki, gdy zobaczą artystów przechodzących koło ich domów (kliknij @42tutaj, a dowiesz się więcej o wędrownych artystach). Wędrowni artyści są widywani, gdy idą na przedstawienie, lub gdy idą ze szkoły przez miasto. Pamiętaj o tym planując rozrywki. Jeśli umieścisz sceny po przeciwnej stronie miasta niż szkoła, artysta będzie musiał przejść koło domostw. Ale nie ustawiaj szkoły zbyt daleko od przybytków rozrywki. Im dłużej artysta będzie musiał iść do sceny, tym bardziej będzie zmęczony i mniej czasu poświęci na przedstawienie, które będzie nudne i mało ciekawe. @PKarczmy nie wymagają zatrudniania artystów, ale muszą być zaopatrzone w @96piwo. @L@LKliknij @165tutaj, aby dowiedzieć się o rozrywce w starożytnym Egipcie."
        }
    }

    message_game_concept_education {
        id: 50,
        
        size [30, 28]
        title {
            text: "Oświata i edukacja",
        }
        subtitle {
            text: "Koncepcja Gry",
        }
        content {
            text: "Oświata jest przywilejem bogatych. Bogaci wiedzą, że nauka w @68szkole to droga do dobrobytu dla ich dzieci, a sami także cenią sobie dostęp do @70bibliotek. @PAni szkoły, ani biblioteki nie mogą funkcjonować bez @97papirusu. Zanim zbudujesz bibliotekę, musisz mieć w @4magazynie papirus, aby wypełnić nim jej półki. @42Wędrowcy potrzebują papirusu, gdy krzewią oświatę wśród ludu. Miasto musi produkować lub @47importować papirus, aby utrzymać struktury swej oświaty. @POdwiedź @27ministra&edukacji, aby się upewnić, że miasto jest w stanie sprostać oświatowym wymaganiom mieszkańców. @PPosiadanie wielu bibliotek i szkół przyczynia się do wzrostu wskaźnika @35kultury. @L@LDowiesz się więcej o tym, jak uczyli się starożytni Egipcjanie klikając@165tutaj."
        }
    }

    message_game_concept_relition {
        id: 51,
        
        size [30, 28]
        title {
            text: "Religia",
        }
        subtitle {
            text: "Koncepcja Gry",
        }
        content {
            text: "W Egipcie czczono 5 głównych Bóstw: Ozyrysa, boga rolnictwa i Nilu, Ptaha, boga rzemiosła; Ra, boga królestwa; Setha, boga wojny oraz Bast, boginię ogniska domowego. Schlebianie tym bogom bardzo się opłaca, a zaniedbanie kosztuje bardzo wiele. @29Minister&wierzeń zna nastroje bogów, więc widuj się z nim często. @PWiele miast posiada bóstwa opiekuńcze. Oczekują one od miasta więcej uwagi niż inne, lokalne bóstwa. Lokalne bóstwa wymagają wprawdzie mniej niż bóstwo opiekuńcze, ale mogą mieć dobry lub zły wpływ na miasto. Niektórzy bogowie mogą być nieznani w mieście, można ich wtedy ignorować. @PNajlepszym sposób na zyskanie łask bogów jest poświęcenie im świątyń i miejsc modłów. Bóstwo opiekuńcze oczekuje wielkiego miejsca modłów, większego niż poświęcone innym bóstwom. Każde lokalne bóstwo oczekuje mniejszej ilości świątyń i miejsc modłów niż bóstwo opiekuńcze, ale oczekuje tej samej liczby miejsc modłów i świątyń jak inne lokalne bóstwa.  @PWzględy bogów można również uzyskać poprzez festiwale, im większe tym lepsze. Wystawne i bogate festiwale są warte organizowania, zwłaszcza gdy bogowie są rozgniewani. Zorganizuj festiwal ku czci rozzłoszczonego boga. On poczuje się lepiej, a Ty zyskasz trochę czasu, aby wystawić mu świątynię. Odwiedź @29ministra&wierzeń, aby zaplanować festiwal. Uważaj: dopóki nie zbudujesz placu festiwalowego, miasto nie może zorganizować festiwalu. Wielkie festiwale wymagają również wielkich ilości @96piwa w @4magazynach. Ponieważ zorganizowanie festiwalu wymaga wiele wysiłku, miasto może zorganizować tylko dwa festiwale w ciągu roku.  @POprócz świątyń i miejsc modłów możesz również budować ku czci bóstw opiekuńczych kompleksy świątyń. Każde miasto może mieć tylko jeden taki kompleks. Niekiedy możesz zbudować kompleks świątyń ku czci lokalnego bóstwa. Jednak uważaj. Bóstwa opiekuńcze miasta mogą być bardzo zazdrosne jeśli taka budowla została poświęcona także innym bóstwom. @PKompleksy świątyń są kosztowne, ale warto wydać na nie pieniądze. Posiadanie ich przynosi miastu wiele korzyści i zwiększa @35wskaźnik dobrobytu. Możesz również dodać wyrocznię i ołtarz do kompleksu świątyń. Dodatki do kompleksów to: @L@L@351Wielka Świątynia Ozyrysa: @P Ołtarz Sebek @P Wyrocznia Min @L@352Wielka Świątynia Ra @P Ołtarz Ma'at @P Wyrocznia Horusa @L@353Wielka Świątynia Ptaha @P Ołtarz Amona @P Wyrocznia Thotha @L@354Wielka Świątynia Setha @P Ołtarz Anubis @P Wyrocznia Sekhmet @L@350Wielka Świątynia Bast @P Ołtarz Isis @P Wyrocznia Hathor @L@LZapewnienie mieszkańcom królestwa wielu miejsc kultu gwarantuje miastu   wysoki @35wskaźnik kultury. @L@LDowiesz się więcej o religii w starożytnym Egipcie klikając @399tutaj."
        }
    }

    message_game_concept_war {
        id: 52
        
        size [30, 28]
        title {
            text: "Wojna"
        }
        subtitle {
            text: "Koncepcja Gry",
        }
        content {
            text: "Wojna jest stałym zagrożeniem dla Egiptu. Niekiedy najeźdźcy z innych ziem atakują Egipt z zamiarem przysporzenia sobie chwały. Czasami niepokoje wewnętrzne targające miastami Egiptu doprowadzają do wojny domowej. Niekiedy sam Faraon decyduje się na poprowadzeniu oddziałów przeciw zbuntowanym miastom lub najeźdźcom. @PMożesz zrobić wiele, aby uchronić miasto przed koszmarem wojny. Buduj @85struktury&obronne, aby uszczelnić granice miasta przed najeźdźcą. Buduj @83forty, @356okręty i @357statki, by zaatakować wrogów zbliżających się do granic miasta. @P@21Minister wojny ostrzeże Cię o zagrożeniach i dostarczy @34komunikaty ostrzegające o ruchach nieprzyjaciela. Możesz śledzić szlak bojowy wroga na @32mapie&świata. @PStrzeż się, by samemu nie sprowokować ataku. Jeśli źle poprowadzisz politykę miasta lub rozzłościsz inne miasta w Egipcie, @35wskaźniki&królestwa spadną. Jeśli spadną zbyt nisko, Twoje miasto może zostać zaatakowane. @PWojna nie ogranicza się do granic miasta. W wielu przypadkach Egipt angażuje się w walki na swoich granicach, jak i całym Świecie. Niekiedy inne miasto lub Faraon może potrzebować niektórych z Twoich oddziałów lub okrętów, aby odeprzeć atak. Wyślij oddziały na usługi Królestwa i odwiedź ministra wojny aby wyznaczyć poszczególne kompanie i statki. Jeśli więcej niż jedno miasto potrzebuje pomocy będziesz musiał odwiedzić @22doradcę&politycznego, aby wybrać miasto, któremu wyślesz pomoc. @L@LWięcej o wrogach starożytnego Egiptu dowiesz się klikając @181tutaj."
        }
    }

    message_tutorial_health {
        id: 53
        
        size [30, 28]
        title { text: "Zdrowie" }
        subtitle { text: "Koncepcja Gry" }
        content {
            text: "Choroby w mieście mogą zniechęcić imigrantów i spowodować wymarcie części populacji. Musisz przedsięwziąć kroki, aby zapewnić zdrowie mieszkańcom.  @PChcąc utrzymać mieszkańców w zdrowiu zapewnij im dostęp do wielu rodzajów żywności i @64lekarzy. Im więcej rodzajów żywności mają do dyspozycji mieszkańcy, tym zdrowiej żyją. Dostęp do @66kostnic również polepsza zdrowie miasta. Czysta woda pitna ze @61źródeł&wody i dostęp do @65aptek pomaga zmniejszyć ryzyko malarii. Zdrowie miasta wpływa na zdrowie każdego z mieszkańców. Upewnij się, że zapewniasz dostęp do służby zdrowia wszystkim mieszkańcom miasta. @PWraz z malarią nawiedzają miasto choroby i inne plagi. Można uniknąć tych wszystkich problemów dzięki starannemu planowaniu. @L@LCHOROBA @PChoroba nawiedza domy, do których zbyt rzadko przychodzą lekarze i które nie mają stałych zapasów żywności. Choroba atakuje domy, ale nie rozprzestrzenia się. Jeśli jednak całe sąsiedztwo ma bardzo kiepski dostęp do lekarzy i żywności, może zostać zaatakowany przez chorobę więcej niż jeden dom. @PUżyj nakładki @18Ryzyko aby zobaczyć, które domy są zagrożone chorobą. Zbuduj więcej szpitali i upewnij się, że @2bazary są zaopatrzone w żywność. Możesz również użyć nakładki @18Lekarze aby sprawdzić, które domy mają dobry dostęp do lekarzy i nakładki @18Dostęp&do&bazaru aby zobaczyć, które domy są odwiedzane przez sprzedawców. @L@LMALARIA @PMalaria jest zagrożeniem wywołanym bliskością wody. Najbardziej zagrożone są domy położone niedaleko rzeki i w pobliżu rozlewisk trzcinowych. Tak jak inna choroba, malaria atakuje poszczególne domy. Może się ona jednak rozprzestrzenić na sąsiednie domy. Chcąc zmniejszyć ryzyko malarii buduj wiele Aptek na tych terenach i sprawdź, które domy dostają wodę ze źródeł. Użyj nakładki @18Malaria, aby zobaczyć, które domy są najbardziej narażone. @L@LZARAZA @PZaraza wybucha, gdy ogólny stan zdrowia miasta jest niski, bez względu na stan zdrowia poszczególnych domów. Tylko jedna rzecz może uratować miasto - utrzymuj zdrowie miasta na należytym poziomie. @PZaraza wybuchając nawiedza najpierw tylko jeden dom. Jeden z przechodniów zaraża resztę domostw na ulicy. W przeciągu jednego miesiąca całe sąsiedztwo podupadnie na zdrowiu. Zielarz z Apteki szybko "
        }
    }

    message_bent_pyramid {
        id: 54,
        
        size [30, 28]
        title {
            text: "Pochyła piramida",
        }
        content {
            text: "Zainspirowani Słońcem architekci, którzy wymyślili pochyłą piramidę powoływali się na promienie słońca. Aby była ona tak jasna i pełna blasku jak Słońce, jej boki były szlifowane i wygładzane . @PŻeby zbudować Pochyłą Piramidę będziesz potrzebował dostaw @95kamienia i @95piaskowca oraz robotników z @8obozu&pracy. Gdy bloki kamienia lub piaskowca są przechowywane w @4magazynach, to chłopi ładują je na sanie i transportują na plac budowy. Żeby właściwie ułożyć kamienie są niezbędne usługi @363cechu&kamieniarzy. @363Cech&stolarzy dostarcza rampy z drewna, który to materiał trzeba do nich dostarczyć. @PPochyła piramida ma dwa rozmiary. @PPrzeczytaj wprowadzenia @370Budowle&Budowa, @373Minister&budownictwa i @369Budowa&Główny&budowniczy, aby uzyskać więcej informacji. @L@LDowiesz się więcej o historii Pochyłej Piramidy klikając @392tutaj."
        }
    }

    message_brick_core_pyramid {
        id: 55,
        
        size [30, 28]
        title {
            text: "Piramida o kamiennym trzonie",
        }
        content {
            text: "Piramidy o kamiennym trzonie są najbardziej skomplikowanymi piramidami jakie możesz budować. Wymagają trzech typów surowców i trzech typów cechów budowlanych. Potrzebujesz @364cegieł, @95piaskowca i @94drewna, aby je postawić. Pomagać Ci w tym będą cechy @363murarzy, @363kamieniarzy i @363stolarzy. Potrzebujesz także chłopów z @8obozów&pracy do ciągnięcia ciężkich cegieł i kamieni oraz do pracy na terenie budowy. @PPiramidy o kamiennym trzonie mogą być małe, średnie i wielkie. Mogą występować również pod postacią kompleksów piramid i kompleksów wielkich piramid. @PPrzeczytaj wprowadzenia @370Budowle&Budowa, @373minister&budownictwa i  @369Główny&budowniczy, aby uzyskać więcej informacji. @L@LDowiesz się więcej o historii zgiętej piramidy klikając @392tutaj."
        }
    }

    message_housing_and_desirability {
        id: 56
        
        size [35, 32]
        title { text: "Domostwo" }
        content {
            text: "Pierwszym krokiem do zbudowania domostwa jest wyznaczenie jego obszaru. Pamiętaj, że wszystkie domostwa muszą być oddalone od siebie na dwa odcinki drogi. Gdy je wytyczysz przybędą imigranci i postawią proste chaty. Obejdą okolicę i znajdą wszystko, czego im potrzeba. Z biegiem czasu mieszkańcy zaczną oczekiwać od miasta zaspokajania ich potrzeb. Gdy będziesz je spełniał mieszkańcy sami będą ulepszać swe domy i warunki w jakich mieszkają. Jakość domostw ma wpływ na @35wskaźnik&miasta - wysoki odwodzi mieszkańców od prób emigrowania i przyciąga do miasta nowych osadników. @PMieszkańcy najbardziej potrzebują czystej @44wody i @45żywności z @2bazarów. Gdy dostarczysz im te podstawowe produkty to zauważysz, że chaty zmieniają się w coraz solidniejsze domki. @PPo żywności i wodzie mieszkańcy zaczynają domagać się innych towarów i usług. Chcą dostaw @1wyrobów&garncarskich, @96piwa i @60płótna. Bogaci żądają również dostępu do @99luksusowych&artykułów, np. biżuterii. Ich gusta stają się coraz bardziej wyszukane i liczą na luksusowe dobra z importu. Oprócz tych towarów mieszkańcy oczekują dostępu do wszystkich rodzajów usług, takich jak @51religia, @49rozrywka, @50oświata i @53zdrowie. Wszystkie te towary i usługi są niezbędne do polepszania ich standardu życia i rozwoju domów w wielkie i stabilne struktury. @PMieszkańcy chcą również mieszkać w atrakcyjnej okolicy. Możesz założyć @79ogrody i budować @79monumenty albo wykładać drogi brukiem lub @79płytkami. Mieszkańcy z pewnością docenią Twoje wysiłki w upiększaniu okolicy i będą w podobny sposób upiększać swe domy. @PNikt nie chce mieszkać w brzydkiej okolicy. Mieszkańcy zrzędzą jeśli ich domostwa są położone zbyt blisko przemysłu lub farm. Wolą mieszkać z dala od hałasu i smrodu tych miejsc. Co więcej, większość mieszkańców myśli, że te miejsca są ohydne. Jeśli musisz umieścić domostwo blisko przemysłu (a niekiedy musisz, aby zapewnić mu siłę roboczą), spróbuj zrekompensować im to poprzez Ogrody, Monumenty i Place oraz łatwiejszy dostęp do towarów i usług. Niekiedy jednak nie jesteś w stanie uniknąć slumsów i brzydoty pewnych dzielnic miasta. @PDomostwa o wysokim standardzie mają liczne zalety. Posiadają pozytywny wpływ na @35wskaźnik&dobrobytu. Są w stanie ugościć więcej mieszkańców, co pozwala na wzrost ludności miasta i jego potencjalnej siły roboczej. Gdy domostwo osiągnie najwyższy poziom rozwoju jego mieszkańcy zostaną @41pisarzami, a co za tym idzie, będą płacić wysokie podatki. @PKlikając prawym przyciskiem myszy na dom dowiesz się, czego on potrzebuje do dalszego rozwoju. Mieszkańcy nie omieszkają Cię o tym poinformować. @L@LStarożytni Egipcjanie żyli w domach o różnych rozmiarach i standardzie.  Kliknij @152tutaj, a dowiesz się więcej."
        }
    }
    
    message_game_concept_roads {
        id: 57,
        
        size [30, 28]
        title {
            text: "Drogi",
        }
        content {
            text: "Na początku drogi to gruntowe ścieżki. Gdy warunki w mieście się poprawiają, mieszkańcy sami zaczynają je brukować. Na wybrukowanej drodze można układać @79place.  @PSprawnie zaplanowane drogi bardzo pomagają w płynnym funkcjonowaniu miasta. @42Wędrowcom świadczącym usługi łatwiej poruszać się po długich, prostych drogach niż po krótkich, pełnych zakrętów i skrzyżowań. @PNiemal wszystkie budowle w mieście potrzebują dostępu do drogi. Jedynymi wyjątkami są ogrody, posągi i forty. Kaplice, mury i domy nie muszą stać bezpośrednio przy drodze, ale muszą być nie dalej niż dwa pola od niej, by korzystać z usług przechodzących wędrowców. @PWędrowcy mogą przekraczać granicę między równiną zalewową a suchym lądem tylko tam, gdzie jest droga.  Ta skarpa jest stroma, błotnista i zdradliwa, ale droga zapewnia bezpieczne przejście. @PWszystkie drogi mają taką samą przepustowość, a wędrowcy chodzą po nich z tą samą prędkością, bez względu na to, czy są wybrukowane. @L@LDroga królestwa @LDroga biegnąca przez twoje ziemie na początku nowej misji to droga królestwa i ma szczególny status.  Tędy przybywają karawany handlowe i imigranci, i tędy odchodzą emigranci.  Każda część miasta potrzebuje drożnego dojścia do drogi królestwa.  Jeśli odetniesz część miasta od tego ważnego traktu, popadnie w zastój.  Dostawcy zmierzający do odciętej enklawy staną w miejscu, dopóki dostęp nie zostanie przywrócony.  Czasem królewscy architekci mogą usunąć postawioną przez ciebie budowlę, która blokuje przejście.   @PNie oznacza to, że każda ulica w mieście musi być fizycznie połączona z drogą królestwa – wystarczy, że wszystkie budynki mają do niej drożne dojście, czy to drogą, czy przez pusty teren. @PZapewne to wszystko, co musisz wiedzieć o drodze królestwa.  Niuanse dostępu budynków większości graczy nigdy nie będą dotyczyć, ale w rzadkich przypadkach można utracić dostęp do drogi królestwa bez żadnej widocznej przeszkody. @PGdy budujesz coś nowego, budowla szuka dojścia do drogi królestwa – siecią dróg miasta lub po otwartym, dostępnym terenie.  Zwykle stawiasz budynek przy istniejącej drodze, więc liczy się jej połączenie z drogą królestwa.  Czasem jednak możesz zbudować coś, co nie przylega do drogi.  Wtedy nowa budowla sprawdza, czy ma dostęp do drogi królestwa przez dzielący je otwarty teren.  Jeśli później połączysz ten budynek z ulicą miasta, wyznaczy on sobie nowy punkt dostępu na tej ulicy.  Jeżeli więc z nowej ulicy nie da się dojść do drogi królestwa (być może blokuje ją właśnie budynek, który do niej podłączono), także budynek przylegający do tej drogi straci dostęp do drogi królestwa. @PWięcej o „punktach dostępu” przeczytasz w następnym rozdziale. @PI ostatnia uwaga o drodze królestwa:  sama fizyczna droga nie ma w sobie nic szczególnego – kluczowe są tylko punkty, w których wchodzi na twoje ziemie i je opuszcza.  Fragmenty drogi królestwa możesz przenosić tak jak każdą inną drogę w mieście, o ile nie zablokujesz dostępu do tych ważnych punktów wejścia i wyjścia. @L@LBudowanie przy dwóch drogach @LCzasem możesz postawić budynek przy dwóch drogach, które nie są ze sobą połączone albo łączą się daleko od niego.  Nie pozwala to wędrowcom wychodzić z budynku ani wchodzić do niego z obu dróg.  Każdy budynek może mieć tylko jeden „punkt dostępu”, a więc tylko jedną czynną drogę. @PPrzypuśćmy, że budujesz magazyn z drogą po południowej stronie.  Wytwórcy, karawany i kupcy bazarowi na południe od magazynu będą z niego korzystać zgodnie z oczekiwaniami.  Teraz załóżmy, że chcesz, by korzystały z niego także zakłady na północy.  Gdy zbudujesz drogę po północnej stronie magazynu, możesz sądzić, że zakłady z północy będą używać drogi północnej, a te z południa nadal południowej.  Budynek może mieć jednak tylko jeden punkt dostępu, więc zakłady na północy nic nie wskórają, dopóki nie zbudujesz łącznika między drogą północną a południową. @PGdy budynek przylega do dwóch lub więcej dróg, wybiera punkt dostępu na podstawie większej sieci dróg.  W powyższym przykładzie, jeśli droga południowa należy do głównej sieci ulic, a nowa północna prowadzi do małej placówki przemysłowej, „punkt dostępu” magazynu znajduje się na drodze południowej.  Jeśli natomiast pierwotna droga południowa prowadzi do mniejszej kolonii, a nowa północna łączy się z głównym miastem, budynek wybierze drogę północną. @PAby uniknąć nieprzewidywalnych zachowań, nie stawiaj budynków stykających się z dwiema niepołączonymi drogami.  Połącz je albo pamiętaj, że tylko jedna z nich będzie prowadzić ruch mogący korzystać z budynku.  Obserwuj wędrowców w okolicy, by ustalić, na której drodze leży punkt dostępu. @L@LKliknij @153tutaj, aby poznać dzieje dróg w starożytnym Egipcie."
        }
    }

    message_game_concept_water_crossings {
        id: 58,
        
        size [30, 28]
        title {
            text: "Przeprawy rzeczne",
        }
        content {
            text: "Są dwa rodzaje przepraw rzecznych: mosty i przystanie promów. Mosty mogą łączyć tylko krótkie odcinki brzegowe. Statki nie mogą żeglować pod mostem, więc budując most upewnij się, czy nie zakłócisz ruchu statków. @PMosty mogą być umieszczane tylko tam, gdzie linia brzegowa jest prosta i to po obu stronach rzeki. Gdy wybierasz właściwe miejsce na most, zobaczysz jego zieloną 'poświatę' przy brzegu (mosty wyceniane są za sztukę). Jeśli nie wybrałeś właściwego miejsca pokaże się czerwony kwadrat. Mosty nie wymagają siły roboczej, ale potrzebują dostępu do dróg. @PPrzystanie promów działają podobnie jak mosty, ale są wielofunkcyjne. Nie blokują przepływu żadnych statków i mogą do nich przybijać wszystkie statki. @PTak jak mosty, przystanie promów muszą zostać umieszczone nad prostym brzegiem. Gdy wybierzesz właściwe miejsce zobaczysz zielony kwadrat. Nie musisz umieszczać kolejnych przystani obok siebie. Możesz wybrać wiele miejsc na innym brzegu pod warunkiem, że jest on prosty. Zielone kwadraty oznaczają właściwe miejsca. @PPonieważ przybysze i emigranci używają własnych łodzi, mogą używać przystani Promów od razu po jej zbudowaniu. Przystanie promów potrzebują robotników. Promów używają @42wędrowcy, tacy jak przewoźnicy, kupcy bazarowi i artyści. Inni wędrowcy nie mogą ich używać. @PAby transportować imigrantów, przystanie promów nie potrzebują dostępu do dróg. Imigranci przejdą przez pole, aby dojść do przystani. Aby przewieźć innych mieszkańców, przystanie muszą być jednak położone przy drodze. @L@LPonieważ @157Nil przecinał ziemie Egiptu, starożytni Egipcjanie używali różnych rodzajów łodzi. Dowiesz się więcej o starożytnym Egipcie i budowie okrętów klikając @179tutaj."
        }
    }
    
    message_game_concept_irrigation {
        id: 59,
        
        size [30, 28]
        title {
            text: "Nawadnianie",
        }
        content {
            text: "Platformy wodne i kanały irygacyjne przynoszą korzyści i dzięki nim Nil dociera na większy areał. Nawadniane ziemie są bardziej żyzne. @PAby odnieść korzyści z nawadniania farm poprowadź kanały irygacyjne. Efekty nie sumują się. Tak długo jednak, jak kanał znajduje się w odległości dwóch odstępów od farmy jest ona nawadniana. @PFarmy na terenach zalewowych są na poziomie wody i ich kanał może być poprowadzony bezpośrednio z rzeki. Jednak inne farmy muszą posiadać platformy wodne łączące je ze źródłem wody, aby zostały nawodnione. @PPlatformy wodne przenoszą wodę o jeden poziom w górę. Mogą być budowane na ziemiach przyległych do zbiornika wodnego lub terenu wylewowego. Platformy wodne przyległe do terenu zalewowego musisz budować na kanale biegnącym od Nilu aż do platformy. @PPołącz kanał z powrotem z platformą, aby nawodnić farmę. Kanały mogą biec przez wszelkie przeszkody oprócz dróg. Jeśli zachodzi taka potrzeba, pobiegną pod drogami. @PPoprzez zwiększanie żyzności gleby zwiększysz plony. Żyzność nie ma wpływu na długość sezonu wegetacyjnego. @PNawodnione farmy muszą znajdować się na uprawnej ziemi; nie można przekształcić ugoru w pole, nawet dzięki nawadnianiu. @PWprowadzenie @45Uprawa&roli powie Ci więcej. @L@LW starożytnym Egipcie kanały irygacyjne przyczyniły się do powiększenia areału. Dowiesz się więcej o nawadnianiu klikając @154tutaj."
        }
    }
    
    message_building_weaver {
        id: 60,
        
        size [30, 28]
        title {
            text: "Tkacz",
        }
        content {
            text: "Tkacze przędą płótno z lnu. Len może być uprawiany na polach albo dostarczany przez partnerów handlowych. Tkacze potrzebują dostępu do wody i siły roboczej. Magazynują len w niewielkich ilościach, które umożliwiają im nieprzerwaną pracę mimo niewielkich zakłóceń w dostawach surowca.  @PPłótno jest ważnym produktem w mieście. Służy do balsamowania zwłok. Potrzebują go @66kostnice aby mogły bez przeszkód pracować. Mieszkańcy chcą mieć zapas płótna w domach do wyrobu ubrań.  Jeśli chcesz dowiedzieć się więcej o znaczeniu płótna i rzemiosła tkackiego w starożytnym Egipcie kliknij @398tutaj."
        }
    }
    
    message_building_water_supply {
        id: 61,
        
        size [30, 28]
        title {
            text: "Źródła wody",
        }
        content {
            text: "Źródła wody i nosiwodowie dostarczają pitną wodę okolicy. Jest ona jedną z pierwszych rzeczy jakiej żądają mieszkańcy, aby poprawić warunki mieszkaniowe. @PŹródła wody potrzebują dróg i siły roboczej. Muszą być umieszczone na terenach trawiastych, które oznaczają obecność wody. Nie możesz ich umieścić na pustyni. @PKiedy dostawca wody ma wszystko co jest mu potrzebne do prawidłowego funkcjonowania wysyła roznosiciela. Roznosiciel wody przemieszcza się po okolicy dostarczając wodę pitną do mijanych domów. Dobrze jest od czasu do czasu skontrolować czy dana okolica jest dobrze zaopatrzona w wodę. Użyj @18nakładki&wody, ażeby zobaczyć, które z domów najczęściej mija roznosiciel. Roznosiciele wody są @42wędrowcami. @PTylko domy potrzebują wody od dostawców i lubią być w ich pobliżu (zobacz wprowadzenie dotyczące @56potrzeb, aby uczynić okolicę atrakcyjniejszą). @PDostawcy wody będą pracować efektywniej po modernizacji źródła wody. Kiedy atrakcyjność danej okolicy będzie odpowiednio wysoka, robotnicy zatrudnieni przy źródle wody unowocześnią budowlę, a nosiwody będą krążyć po okolicy z większą częstotliwością. @L@LKliknij tutaj, aby dowiedzieć się więcej o wyzwaniach, które stały przez starożytnymi Egipcjanami w kwestii dostarczania czystej wody do picia."
        }
    }

    message_building_well {
        id: 62,
        
        size [30, 28]
        title {
            text: "Studnie",
        }
        content {
            text: "Studnie są podstawowym źródłem @44wody&pitnej. Tylko najbiedniejsze okolice będą zadowolone z dostępu do studni. Dla domów o bardziej rezydencjonalnym charakterze potrzebne są odwiedziny @61dostawców&wody. @PStudnie nie potrzebują dostępu do dróg i robotników. Muszą być usytuowane na terenach trawiastych, które oznaczają obecność wody gruntowej. Studnie mają pozytywny wpływ na @56potrzeby. @PZobacz @18nakładkę&wody, ażeby sprawdzić obszary mające dostęp do wody.  @L@LAby więcej dowiedzieć się o starożytnych studniach egipskich kliknij @156tutaj."
        }
    }

    message_building_dentist {
        id: 63,
        
        size [30, 28]
        title {
            text: "Dentysta",
        }
        content {
            text: "Bogatsi mieszkańcy ceniący sobie dobre jedzenie, a także stan swojego uzębienia, chcą mieć łatwy dostęp do dentysty. W kraju, gdzie w dostawach żywności jest wszechobecny piasek, dentyści mają pełne ręce roboty. Dentyści podnoszą wskaźniki @56potrzeb pobliskich domów, ale nie mają znaczenia dla @53zdrowia&miasta. @L@LUżyj nakładki @18zdrowie i zobacz dentystów pracujących w mieście.  @L@LKliknij @158tutaj i przeczytaj więcej o znaczeniu dentystów w starożytnym Egipcie."
        }
    }

    message_building_physician {
        id: 64,
        
        size [30, 28]
        title {
            text: "Lekarz",
        }
        content {
            text: "Lekarze pomagają zachować @53zdrowie&miasta na porządnym poziomie. Ich wizyty przyczyniają się do zmniejszenia ryzyka zachorowań.  @PMieszkańcy chcą mieć lekarzy w pobliżu, bez których @56rozbudowywanie miasta jest ograniczane. @PGabinety lekarskie wymagają pracowników i dostępu do dróg. @PWizyta u @26ministra&zdrowia pomoże Ci ocenić liczbę lekarzy w mieście.  @L@LKliknij @160tutaj i przeczytaj więcej na temat leczenia w starożytnym Egipcie."
        }
    }

    message_building_apothecary {
        id: 65,
        
        size [30, 28]
        title {
            text: "Apteka",
        }
        content {
            text: "Aptekarze pracują w okolicznych aptekach zatrudniając zielarzy.  Zielarze usuwają podczas swoich wędrówek napotkanych @53zarażonych mieszkańców.  @PBy móc sprawnie funkcjonować potrzebują pracowników i dostępu do dróg. Aby ustalić ścieżki zielarzy użyj @18nakładki&Zdrowie. Zobaczysz też wszystkich zielarzy i zatrudniających ich aptekarzy, a także jaki dostęp do usług zielarzy mają poszczególne domy. @P@26Minister&zdrowia udzieli Ci więcej informacji.  @L@LKliknij @159tutaj i przeczytaj więcej na temat aptekarzy w starożytnym Egipcie."
        }
    }

    message_building_mortuary {
        id: 66,
        
        size [30, 28]
        title {
            text: "Kostnica",
        }
        content {
            text: "W Kostnicach specjaliści od balsamowania zwłok przygotowują zmarłych do ich ostatniej podróży. @PDbając o zmarłych, kostnice przyczyniają się do wzrostu @53zdrowia&miasta. Jak większość budynków, również kostnice wymagają pracowników i dostępu do dróg. Potrzebują również @60dostaw&płótna, które tkane jest w mieście albo dostarczane przez @47partnerów&handlowych. Płótna używa się do owijania ciała zmarłego w trakcie balsamowania zwłok. @PChociaż mieszkańcy chcą mieć dostęp do kostnic, to nie są zadowoleni z ich bliskości, ponieważ są znane z przykrych zapachów. @PChcąc ustalić położenie kostnic kliknij @18nakładkę&zdrowie. Zobaczysz specjalistów od balsamowania zwłok zajmujących się zmarłymi i przemierzających okolice. @26Minister&zdrowia udzieli ci więcej informacji na temat kostnic w mieście.  @L@LBalsamowanie było integralną częścią obrzędu grzebania zmarłych i wiary w życie po śmierci w starożytnym Egipcie. Kliknij @161tutaj, a dowiesz się więcej na temat tego obrzędu."
        }
    }

    message_building_shrine_and_temple {
        id: 67,
        
        size [30, 28]
        title {
            text: "Świątynie i miejsca kultu",
        }
        content {
            text: "Nie możesz czcić bogów bez świątyń i miejsc kultu. Zarówno bogowie, jak i bóstwa opiekuńcze domagają się uwagi, toteż mieszkańcy oczekują dostępu do miejsc kultu. Chcąc dowiedzieć się więcej na temat znaczenia bogów dla miasta zobacz @51religię. Chcąc zasięgnąć szczegółowych informacji o każdej świątyni, wybierz: @L@P@350Kompleks&Świątynny&Ozyrysa @P@351Kompleks&Świątynny&Ra @P@352Kompleks&Świątynny&Ptaha @P@353Kompleks&Świątynny&Setha @P@354Kompleks&Świątynny&Bastet @L@PKaplice są niewielkimi monumentami poświęconymi jednemu bóstwu. Nie potrzebują bezpośredniego dostępu do dróg, ale muszą stać od niej w odległości dwóch pól po to, by mogły być obsługiwane przez strażaków i architektów. Nie wymagają robotników i nie produkują żadnych wędrowców, w związku z tym nie nadają się do rozwijania religii. Ich głównym celem jest zaspokojenie bogów. @PZbuduj świątynie, aby zapewnić mieszkańcom miejsca kultu, a przez to zaspokoić bogów. Świątynie muszą mieć dostęp do drogi i kapłanów. W czynnej świątyni zobaczysz kapłanów głoszących religię wśród ludzi. Podobnie jak kaplice, świątynie czczą jedno bóstwo. @PKaplice i świątynie podnoszą @56wartość okolicznych posiadłości. Mają także udział we @35wskaźniku&kultury. @L@LReligia spełniała bardzo ważną rolę w kulturze i tradycji mieszkańców starożytnego Egiptu. Jeśli chcesz dowiedzieć się więcej na ten temat kliknij @399tutaj."
        }
    }

    message_building_scribal_school {
        id: 68,
        
        size [30, 28]
        title {
            text: "Szkoły",
        }
        content {
            text: "Szkoły kształcą bogatą młodzież. @PDo poprawnego funkcjonowania muszą mieć dostęp do dróg i robotników. Potrzebują również @97papirusu. Gdy szkoła funkcjonuje prawidłowo nauczyciele chodzą ulicami nauczając uczniów w domach. Za każdym razem, gdy nauczyciel wychodzi ze szkoły, aby znaleźć uczniów zabiera ze sobą kilka zwojów papirusu, by uczniowie mogli wprawiać się w pisowni hieroglifów. Każda szkoła może pomieścić niewielką ilość papirusu. Dlatego jeśli lekcje mają się odbywać, konieczne jest aby produkcja papirusu kwitła albo napływały dostawy od @47partnerów&handlowych. @P@27Minister&edukacji zna ilość działających w mieście szkół. @18Nakładka&edukacji pokazuje lokalizację szkół i dostęp domów do nauczycieli. Szkoły mają udział we @35wskaźniku&kultury miasta. @L@LWielu starożytnych Egipcjan traktowało edukację jako drogę do sukcesu w przyszłości. Kliknij @163tutaj, aby dowiedzieć się więcej o starożytnym systemie kształcenia."
        }
    }

    message_building_sun_temple {
        id: 69,
        
        size [30, 28]
        title {
            text: "Świątynia Słońca",
        }
        content {
            text: "Świątynia Słońca jest symbolem kultu Słońca, które Faraonowie  obdarzyli szczególnymi względami. @PBudowa tej świątyni wymaga @95piaskowca i @94drewna. Do jej wykonania będziesz potrzebować usług @363cechu&stolarzy, @363kamieniarzy i robotników z @8obozu&pracy. @PW Świątyni Słońca najważniejszym elementem jest obelisk z piaskowca. Zanim jednak będzie możliwa jego budowa trzeba zgromadzić odpowiednią ilość piaskowca w miejskim @4magazynie. Po tym można przystąpić do budowy. Wybierz Świątynię Słońca z Religijnych Konstrukcji (z listy monumentów) i wybierz miejsce. Jeżeli będzie właściwie zobaczysz zielony zarys pomnika. Kliknij, aby zacząć budowę obelisku wewnątrz świątyni.  @PPo położeniu kamienia, stolarze budują rusztowanie wokół obelisku. Następnie kamieniarze ozdabiają jego ściany. Kiedy skończą obelisk, zaczynają pracę nad resztą. Najpierw budują kruchtę, potem kamienną ścianę. Kiedy kamieniarze skończą ścianę zabierają się do pracy nad główną świątynią. Aby zbudować te elementy, kamieniarze potrzebują wiele sań piaskowca dostarczanych przez chłopów. Podczas pracy nad główną świątynią, kruchtą i ścianą inni kamieniarze układają dekoracyjne kafle pomiędzy ścianami. @PPo zakończeniu prac przy budowie głównej świątyni i położeniu wszystkich kafli Świątynia Słońca jest gotowa. @POdwiedź @369kierownika&budowy by uzyskać informacje o postępie budowy. Równie pomocny może być @373minister&wierzeń. @L@LPrzeczytaj o historii świątyń słońca i innych monumentów klikając @396tutaj."
        }
    }

    message_building_library {
        id: 70,
        
        size [30, 28]
        title {
            text: "Biblioteka",
        }
        content {
            text: "Bogatsi mieszkańcy żądają dostępu do bibliotek. Biblioteki podnoszą wartość posiadłości i mają udział we @35wskaźniku&kultury. @PBez papirusów na półkach, biblioteki byłyby bezużytecznymi budynkami. Możesz zbudować bibliotekę dopiero po zgromadzeniu @97papirusu w @4magazynie. Jeśli wybudujesz bibliotekę musisz zapewnić zapas papirusu w samej bibliotece, aby mogła właściwie funkcjonować. Co więcej do właściwego jej funkcjonowania potrzebne są : drogi i siła robocza. Kiedy biblioteka ma wszystko co jest potrzebne, wysyła bibliotekarza do lokalnej wspólnoty. Bibliotekarz opuszczając bibliotekę zabiera ze sobą papirus po to, by rozprowadzać literaturę wśród mieszkańców. @PJeśli chcesz znać ilość bibliotek w mieście, odwiedź @27ministra&edukacji. Jeśli chcesz poznać usytuowanie bibliotek, użyj @18nakładki&Edukacja. Możesz także pójść szlakiem bibliotekarzy. @L@LJeśli interesują Cię informacje na temat tradycji literackich i bibliotek w Starożytnym Egipcie, to kliknij @164tutaj."
        }
    }

    message_building_booth {
        id: 71,
        
        size [30, 28]
        title {
            text: "Stragan",
        }
        content {
            text: "Stragany są najmniejszymi i najtańszymi @49miejscami&rozrywki, które możesz zbudować. @PStragan ma scenę goszczącą żonglerów, którzy swoimi akrobatycznymi ewolucjami i sztuczkami zabawiają tłum.  @PStragany muszą być ustawione na przecięciu się dróg tj. skrzyżowaniach albo w kształcie litery 'T' oznacza to specjalny dostęp do drogi. Stragany muszą mieć swoich pracowników i żonglerów. Pracownicy Straganu uważają na tłum i asystują żonglerowi podczas jego występu. Żongler trenuje w @75szkole akrobatyki, a także występuje na scenie na @72estradach i @73pawilonach. @PDomy chcąc się @56rozbudowywać muszą mieć dostęp do rozrywki. Żonglerzy przynoszą korzyści mijanym domom. Stragan w okolicy podnosi jej potrzeby. Czynne stragany wnoszą wkład do we @35wskaźnik&kultury w mieście. @POdwiedzając @28ministra&rozrywki dowiesz się ilu żonglerów pracuje w mieście. @18Nakładka&Rozrywki pokaże, gdzie w mieście występują i przechadzają się żonglerzy. @L@LStarożytni Egipcjanie byli pionierami żonglerki. Kliknij @169tutaj, a dowiesz się więcej."
        }
    }

    message_building_bandstand {
        id: 72,
        
        size [30, 28]
        title {
            text: "Estrada",
        }
        content {
            text: "Estrady są miejscami średniej wielkości z dwoma scenami: na jednej goszczą żonglerzy, na drugiej występują muzycy. Sceny są w różnych rogach estrady. @PEstrady muszą być ustawione na przecięciu się dróg tj. skrzyżowaniach albo w kształcie litery 'T'. Estrady muszą mieć swoich pracowników, obsługujących artystów, a także wyszkolonych żonglerów i muzyków. Artyści kształcą się w @75centrach&szkoleniowych. @PDomy chcąc się @56rozbudowywać muszą mieć dostęp do rozrywki. Żonglerzy i muzycy przynoszą korzyści mijanym domom. Estrada w podnosi potrzeby okolicy. Czynne Estrady wnoszą wkład w @35wskaźniki&kultury w mieście. @POdwiedzając @28ministra&rozrywki dowiesz się ilu żonglerów i muzyków pracuje w mieście. @18Nakładka&Rozrywki pokaże gdzie w mieście artyści występują i przechadzają się. @L@LStarożytni Egipcjanie byli znakomitymi muzykami. Kliknij @170tutaj, a dowiesz się więcej. O ich umiejętnościach żonglerskich dowiesz się klikając @169tutaj."
        }
    }

    message_building_pavilion {
        id: 73,
        
        size [30, 28]
        title {
            text: "Pawilon",
        }
        content {
            text: "Będąc największymi atrakcjami w mieście, pawilony goszczą trzy sceny: jedną dla żonglerów, jedną przeznaczoną na koncerty oraz trzecią przeznaczaną na inne widowiska. Żaden z obywateli nie będzie z pewnością narzekał mieszkając w pobliżu pawilonu. @PPawilony muszą być umieszczone na skrzyżowaniach lub miejscach ich zbiegania się. Wymagają wprawnych żonglerów, muzyków i tancerzy. Artyści otrzymują wykształcenie w @75centrum&szkolenia. @PDomy potrzebują dostępu do @49rozrywki aby się rozwijać, a artyści przynoszą korzyści wszystkim domom, które mijają. Działające pawilony również podnoszą się @35wskaźnik&kultury.  @PWizyta u @28ministra&rozrywki powie Ci ilu żonglerów, muzyków i tancerzy pracuje w mieście. Nakładka @18Rozrywka pokazuje artystów, którzy pracują i przechadzają się po ulicach. @L@LZobacz jak wyglądał szał tańca w starożytnym Egipcie klikając @171tutaj. Dowiesz się o muzyce klikając @170tutaj, a o żonglerce klikając @169tutaj."
        }
    }

    message_building_senet_house {
        id: 74,
        
        size [30, 28]
        title {
            text: "Karczma",
        }
        content {
            text: "Karczma oferuje ludziom rozrywkę w postaci gry senet, która opisuje podróż w życie pośmiertne. Pijąc piwo mieszkańcy oddają się uciechom i świętują. Oprócz siły roboczej i dostępu do dróg, potrzebuje zapasów @96piwa. @POdwiedź @28ministra&rozrywki i dowiedz się ile karczm jest w mieście. Użyj Nakładki @18Rozrywka, aby zobaczyć, które domy mają do nich dostęp. @PLudzie nie lubią mieszkać blisko karczm (kliknij @56tutaj). Klientela jest głośna i często pijana - zwłaszcza ci, którzy przegrali wysokie stawki. @L@LSenet to więcej niż gra. Dowiedz się więcej o nim, klikając @172tutaj."
        }
    }

    message_building_trading_centers {
        id: 75,
        
        size [30, 28]
        title {
            text: "Centrum Szkolenia",
        }
        content {
            text: "Aby nauczyć się rzemiosła, żonglerze, tancerze i muzycy muszą uczyć się w specjalnych ośrodkach. Każda dyscyplina ma swe miejsce: żonglerzy uczą się trików w szkołach, muzycy studiują w konserwatoriach, a tancerze w szkołach tańca. @PKażdy z tych budynków wymaga dostępu do dróg i własnej obsługi. Gdy artyści skończą swe nauki, podążają do przybytków rozrywki potrzebujących ich usług. Gdy przechodzą obok domów, te otrzymują dostęp do rozrywki. @PArtyści po przybyciu występują przez kilka dni. Kliknij prawym przyciskiem myszy na budowlę, a dowiesz się, jacy artyści pracują i przez ile dni będą grać. Im bliżej szkoły znajduje się scena, tym dłużej będzie trwał występ. Gdy show się kończy, artyści wracają do domów. Jeśli nie wyszkolisz nowych artystów na ich miejsce, rozrywka w mieście zaniknie, a mieszkańcy będą smutni. @PMieszkańcy nie mają nic przeciwko temu, aby mieszkać blisko szkoły żonglerów. Ich zabawy z piłkami są tak samo zabawne podczas prób, jak podczas występów. Nikt jednak nie lubi mieszkać blisko szkół tańca i konserwatoriów. Gdy adepci tych nauk ćwiczą, dźwięki które wydają są nie do zniesienia. @PAby odnaleźć artystów podążających na występ użyj nakładki @18Rozrywka. @L@LEgipcjanie znali wiele uciech. Kliknij @165tutaj, a dowiesz się więcej."
        }
    }

    message_building_courthouse {
        id: 76,
        
        size [30, 28]
        title {
            text: "Sądy",
        }
        content {
            text: "Sądy są wielofunkcyjnymi strukturami miejskimi. Oprócz tego, że służą zwalczaniu @36przestępczości, to przechowują również część bogactw miejskich. Mieszkańcy cenią sobie bezpieczeństwo, które sąd zapewnia i lubią mieszkać blisko jego monumentalnych murów. @PSądy potrzebują dostępu do dróg i siły roboczej zanim mogą wysłać oddziały do patrolowania ulic miasta. Obecność oddziału w sąsiedztwie zmniejsza ryzyko zaistnienia przestępstwa. Oddział zapobiega przestępstwu; jeśli zbrodnia miała miejsce wcześniej, to oddział taki jest już bezsilny. @PCzęść miejskich @48pieniędzy jest przechowywana w sądzie. Nie jesteś w stanie ocenić ile każdy sąd powinien ich posiadać. @30Minister&finansów jest dużo większym ekspertem w tej dziedzinie i wspaniale oceni tę ilość. @L@LSądy były bardzo oblegane w starożytnym Egipcie. Dowiesz się więcej o starożytnym egipskim prawie klikając @183tutaj."
        }
    }
    
    message_building_palace {
        id: 77,
        
        size [30, 28]
        title {
            text: "Pałac",
        }
        content {
            text: "Pałac jest siedzibą władz miasta. @PPałac jest bardzo ważnym obiektem i powinieneś zbudować go jak najszybciej. Miasto może sobie pozwolić tylko na jeden pałac. W zależności od Twojej rangi w mieście, możesz budować pałac wiejski, pałac miasteczkowy lub pałac miejski. @PMiasto musi posiadać pałac, aby zbierać podatki. Mieszkańcy będą powątpiewać w Twoją władzę dopóki nie potwierdzisz w mieście swej obecności. Możesz w nim również zmienić stawki podatków. Kliknij prawym przyciskiem myszy na temat pałac i użyj strzałek u góry ekranu, aby ustalić stawkę. Więcej o podatkach znajdziesz klikając @48tutaj. @PSchowki pałacowe przechowują część funduszy miasta. Ekran, który pojawia się gdy klikniesz prawym przyciskiem myszy na pałac powie Ci ile dokładnie znajduje się w nim pieniędzy. Sprawdź @48pieniądze, aby zorientować się w funduszach przechowywanych w całym mieście. @PPałac dostarcza również informacji o najważniejszych wskaźnikach miasta. Trzymaj kursor nad budowlą, a pokażą się wszelkie nowe informacje o stawkach podatkowych, wskaźnikach i bezrobociu. @PJeśli miasto posiada @93kopalnię&złota to pałac pełni wtedy bardzo ważną funkcję. Złoto jest transportowane bezpośrednio z kopalni do pałacu, gdzie jest oczyszczane i przetapiane na pieniądze. Monety płyną bezpośrednio do skarbca miejskiego. Złoto nigdy nie wędruje tu okrężną drogą. @PGdyby przypadkiem Faraon zaszczycił miasto swą osobą to będzie nocował w pałacu. @PSiedziba władzy jest jednym z najpiękniejszych i najbardziej szacownych budynków w mieście. Ludzie uwielbiają  mieszkać blisko - niektórzy myślą, że dodaje im to splendoru.   @PPałac potrzebuje dostępu do dróg i obsługi. Potrzebuje także w razie wizyty oficjalnej osoby dostępu do wody gruntowej. Dlatego przynajmniej jedna część budynku powinna zostać zbudowana na trawiastej nawierzchni.  @L@LDowiesz się o starożytnych Egipskich rządach i biurokracji klikając @174tutaj."
        }
    }

    message_building_mansion {
        id: 78,
        
        size [30, 28]
        title {
            text: "Rezydencje",
        }
        content {
            text: "Zbuduj najokazalszy budynek w mieście, aby przypieczętować swoją pozycję. Twoja rezydencja przechowuje rodzinne bogactwa. Nie otrzymasz @48zapłaty zanim nie zbudujesz domu dla siebie. Mieszkańcy chcą się upewnić kim jesteś, zanim pozwolą wypłacić Ci wynagrodzenie.  @LTwoje wynagrodzenie jest ustalone tak, aby odpowiadało Twemu doświadczeniu. Jeśli wydaje Ci się, że zasługujesz na więcej lub mniej, możesz ustalić swój własny poziom wynagrodzeń. Kliknij prawym przyciskiem myszy na temat rezydencje, a pokaże się ekran wyświetlający klawisz Twojego obecnego poziomu zarobków. Kliknij ten klawisz; zobaczysz listę wszystkich funkcji w mieście i ich zarobki. Wybierz nowe wynagrodzenie z listy, a otrzymasz właściwą kwotę. Jednak pamiętaj: płacenie sobie więcej niż jesteś wart może mieć zły wpływ na @35notowania&królestwa. Możesz również ustalić swoje wynagrodzenie odwiedzając @30ministra&finansów. @PTwoja rezydencja wymaga dostępu do dróg i wód gruntowych. Dlatego też część budynku powinna zostać zbudowana na trawiastej nawierzchni. @PW zależności od możliwości miasta i Twej rangi, możesz budować rezydencje rodzinne lub super-luksusowe rezydencje wielopokoleniowe. @L@LFaraonowie mieszkali w olbrzymich domach. Dowiesz się o tym więcej klikając @175tutaj."
        }
    }
    
    message_building_garden_plaze_statue {
        id: 79,
        
        size [30, 28]
        title {
            text: "Ogrody, place i monumenty",
        }
        content {
            text: "Dostęp do żywności i usług jest niezbędny dla zapewnienia komfortu mieszkańcom, ale czym będzie ich życie bez pięknego otoczenia? Ogrody, place i monumenty podnoszą wartość estetyczną otoczenia. Żadna z tych struktur nie wymaga siły roboczej i wszystkie mogą zostać zbudowane poprzez wybranie odpowiedniego klawisza z listy 'estetyki miasta'.  @POgrody są ulubionymi miejscami odpoczynku po całym dniu pracy w trudzie i znoju. Nie wymagają dostępu do dróg.   @PPosągi przypominają mieszkańcom o chwale starożytnego Egiptu. Mogą mieć różną wielkość: małą, średnią i ogromną. Chcąc je zbudować po prostu wybierz rozmiar i znajdź odpowiednie miejsce. Trzymając kursor na tym wybranym miejscu wciśnij 'R' na klawiaturze. W czasie przytrzymywania klawisza możesz wybrać cztery monumenty; będą się one obracać. Gdy wybierzesz ich ustawieni, kliknij. Pomniki nie wymagają dostępu do dróg. @G72 @PPlace to po prostu wielkie @57drogi. Mogą powstać tam, gdzie drogi zostały wybrukowane. Mieszkańcy brukują drogi, gdy podoba im się @56otoczenie. Place budujesz podobnie jak drogi. Kliknij klawisz placów, a pokryjesz je chodnikiem. Place nie zmieniają funkcji dróg w mieście. Możesz pokryć wielkie obszary poprzez przeciąganie myszy, lecz uważaj na koszty. @L@LOgrody były niemal koniecznością w starożytnym Egipcie. Kliknij @176tutaj, aby przeczytać o sztukach publicznych w Egipcie."
        }
    }
    
    message_building_tax_collector {
        id: 80,
        
        size [30, 28]
        title {
            text: "Poborcy podatkowi",
        }
        content {
            text: "Poborcy podatkowi patrolują ulice aby się upewnić, że  mieszkańcy płacą należne podatki. @PPoborcy podatkowi urzędują w swych biurach i potrzebują z nich dostępu do dróg i siły roboczej. Aby mogli rozpocząć swą pracę miasto musi dysponować @77pałacem. @PW ich biurach przechowywana jest część funduszy miejskich.  @PTy ustalasz stopy podatkowe, co nie jest łatwym zadaniem. Musisz wyważyć pomiędzy potrzebami skarbca, a cierpliwością poddanych. Jeśli nałożysz zbyt wysokie podatki ludzie zaczną opuszczać miasto. Jeśli jedynie część mieszkańców płaci wysokie podatki - @39nastroje&w&mieście pogorszą się, co może popchnąć ich do @36zbrodni. Skonsultuj się w tej sprawie z @30ministrem&finansów. Wprowadzenie o @48pieniądzu również pomoże Ci w tym zadaniu. @L@LStarożytni Egipcjanie płacili podatki Faraonowi. Kliknij @173tutaj, aby uzyskać więcej informacji o podatkach w starożytnym Egipcie."
        }
    }

    message_building_architect_post {
        id: 81,
        
        size [30, 28]
        title {
            text: "Biuro architekta",
        }
        content {
            text: "Wielkie struktury, jak magazyny, kopalnie, spichlerze, świątynie i wielkie świątynie mogą łatwo lec w gruzach. Architekci patrolują ulice naprawiając zniszczenia i wady budynków. Urzędują oni w biurze architektów. @G68 @PBiuro architektów potrzebuje dostępu do dróg i siły roboczej, aby sprawnie działać.  @PMożesz sprawdzić, czy poszczególne budowle są zagrożone używając Nakładki @18Zagrożenie:&Zawalenie&się. Jeśli zauważysz, że jakieś budynki są zagrożone zawaleniem, to ustaw w ich pobliżu biuro architekta, aby zapewnić im ochronę. @PZawalenie się budowli może mieć katastrofalne skutki. Jeśli zawali się @3spichlerz lub @4magazyn, wszelka żywność i towary znajdujące się w nich zostaną zniszczone."
        }
    }

    message_building_shipwright {
        id: 82,
        
        size [30, 28]
        title {
            text: "Stocznia",
        }
        content {
            text: "Stocznie służą zarówno łodziom handlowym, jak i wojskowym. Budują łodzie rybackie do @84połowów, @356okręty&dla&armii oraz @357statki&transportowe. Stocznia wymaga prostego odcinka wybrzeża. Gdy wybierzesz właściwe miejsce, zobaczysz zieloną poświatę stoczni. @PBuduj stocznie na żeglownych wodach, np. na Nilu lub nad morzem. Stocznie umieszczone przy wąskich zatoczkach nie będą mogły wodować swoich statków. Może to storpedować Twoje wysiłki i statki nie dopłyną do przystani. @PStocznie potrzebują siły roboczej i dostępu do dróg. Poza łodziami rybackimi wymagają zapasów drewna do budowy. Stocznie otrzymują rozkaz budowy okrętów bezpośrednio z doków. Gdy łódź jest gotowa płynie ze stoczni do właściwej przystani. Jeśli nie musisz szybko budować wielu łodzi stocznia powinna zaspokoić Twoje potrzeby. @PGdyby okręt został uszkodzony w bitwie - wyślij go do stoczni celem naprawy. Statki ciężko uszkodzone zostają tam skierowane przez ich kapitana. Stocznia naprawi statek jeśli posiada zapasy drewna. @PStocznie nie budują statków używanych przez @58przystanie&promowe. Przewoźnicy dostarczają łodzie sami, a także imigranci posiadają własne łodzie.  @PStocznie są bardzo głośne, nikt nie chce mieszkać w ich pobliżu. @L@LStarożytni Egipcjanie budowali łodzie o różnych rozmiarach i kształtach. Dowiesz się więcej o starożytnym przemyśle, klikając @179tutaj."
        }
    }
    
    message_building_dock {
        id: 83,
        
        size [30, 28]
        title {
            text: "Dok",
        }
        content {
            text: "Niektóre miasta mają @47partnerów&handlowych transportujących towary wodą. Musisz więc posiadać dok, gdzie będą mogły cumować przybyłe z towarami statki. Zbuduj dok dla barek. Umieścić go na Nilu lub nad morzem. Dok budowany nad małym kanałem nie będzie mógł przyjąć statków handlowych. @PAby sprawnie działać, doki muszą mieć również dostęp do dróg i siły roboczej. Gdy okręt handlowy cumuje, tragarze rozładowują towary i przenoszą je do @4magazynów. Ładują też towary przeznaczone na eksport. Dobrze jest zbudować magazyn blisko doków, aby skrócić rozładunek. @PDoki mają zły wpływ na @56potrzeby&ludności."
        }
    }

    message_building_fishing_wharf {
        id: 84,
        
        size [30, 28]
        title {
            text: "Przystanie rybackie",
        }
        content {
            text: "Rybacy mogą łowić tam, gdzie widać skaczące nad wodą ryby. Miasto potrzebuje w takim wypadku więcej łodzi rybackich. @PŁodzie rybackie cumują przy przystaniach rybackich. Przystanie należy budować na prostym skrawku wybrzeża, jedna część struktury musi zwisać nad wodą. Upewnij się, czy łodzie mogą opływać wody blisko przystani. Stocznie umieszczone przy wąskich zatoczkach nie będą mogły wodować swoich statków. Może to storpedować Twoje wysiłki i łodzie nie dopłyną do przystani. @PZasoby ryb są ograniczone, lecz nie powinny zostać całkowicie wyczerpane. Ludzie nie mogą przetrwać wyłącznie na rybim mięsie. @PPrzystanie rybackie śmierdzą i nikt nie chce mieszkać w ich @56pobliżu. @L@LKliknij @186tutaj, a dowiesz się więcej o rybołówstwie w starożytnym Egipcie."
        }
    }

    message_building_defensive_structures {
        id: 85,
        
        size [30, 28]
        title {
            text: "Konstrukcje obronne",
        }
        content {
            text: "Przed zbliżającym się do granic miasta nieprzyjacielem broni miasta @37wojsko i @356marynarka.  @L@LMury obronne @LPodstawowym elementem obrony jest mur. Chcąc zbudować mur wybierz go z konstrukcji militarnych na liście konstrukcji obronnych. Kliknij i przeciągnij mysz, aby zbudować duże fragmenty muru za jednym razem, podobnie jak budujesz drogi. @PMury zbudowane z jednej warstwy powstrzymają wroga na krótko. Najlepszą ochronę miasta przed atakiem stanowi gruby mur złożony z kilku warstw. Aby przebić się przez taki mur, wróg potrzebuje znaczenie więcej czasu.    @PMury mogą być budowane z takich materiałów, jakie są pod ręką, dlatego do jego budowy nie trzeba specjalnie transportować kamienia. Jednak ich budowa drogo kosztuje i musisz zdecydować, jak duży obszar chcesz otoczyć murem. @PMury nie potrzebują dostępu do dróg i stanowią niepożądane sąsiedztwo. @L@LWieże @LWieże zwiększają skuteczność murów. Obsadzane są przez strażników wyszkolonych w miejskiej komendzie dla @88rekrutów. Strażnicy rzucają oszczepami w na tyle odważnych bądź ryzykanckich napastników, którzy znajdą się w polu rażenia. @PJeśli mur jest wystarczająco gruby aby po nim chodzić, to wieże wysyłają na patrole wartowników, którzy zarzucają gradem strzał nadchodzącego wroga. @PWieże mogą być wbudowane w mury obronne o podwójnej grubości. Muszą mieć dostęp do dróg, robotników i wartowników z komendy rekrutów. Nie możesz budować zbyt grubych murów, ponieważ strzały wartowników z wież nie przelecą na stronę wroga.   @L@LBramy wjazdowe @PNie jesteś w stanie otoczyć murami całego miasta, chociaż byłoby to bardzo korzystne przedsięwzięcie. Musisz mieć bramy wjazdowe, aby mogli nimi przejeżdżać imigranci i kupcy. @PZbuduj bramy w tych miejscach, gdzie do murów dochodzą główne drogi. Trzymając kursor myszy w wybranym miejscu wciśnij 'R', aby zmienić kierunek ustawienia bramy. W wybranym miejscu automatycznie przylega ona do Muru. Jeśli zaistnieje groźba ataku ze strony nieprzyjaciela wartownicy zamkną bramy, aby go powstrzymać. @PBramy wjazdowe pozwalają przejść wędrowcom do miejsca ich przeznaczenia, ale zawracają wędrowców przemieszczających się bez konkretnego celu (kliknij @42tutaj, a dowiesz się więcej o wędrowcach). @PChcesz wiedzieć więcej o wojnie, kliknij @52tutaj. @L@LW starożytnym Egipcie miasta dobrze broniły się przed wrogiem. Jeśli chcesz wiedzieć więcej na ten temat, to kliknij @182tutaj."
        }
    }

    message_building_police_station {
        id: 86,
        
        size [30, 28]
        title {
            text: "Posterunki policji",
        }
        content {
            text: "Posterunkowi patrolują okolice kontrolując przestępczość. @PStacjonują w posterunkach, które wymagają dostępu do dróg i siły roboczej. Gdy posterunki są aktywne, powiewa nad nimi flaga. @PSama obecność policjanta zmniejsza przestępczość w okolicy. Gdyby to nie starczyło, będzie przestępców zwalczał i eliminował 'ręcznie'.  @PPolicjanci służą pomocą miastu w razie ataku nieprzyjaciela i ataków dzikich zwierząt. Jednak jeden policjant nie stanowi ochrony przed stadem zwierząt lub oddziałem nieprzyjaciela. Będzie on walczył na śmierć i życie, ale w pojedynkę nie pokona wrogów. Jedyna szansa w tym, by posterunkowi trzymali się razem. Walka z nieprzyjacielem i dzikim zwierzem to zadanie dla wojska. @G55 @PChcąc sprawdzić, które dzielnice miasta wydają przestępców użyj Nakładki @18Ryzyka. Pomoże ona w zaplanowaniu rozmieszczenia posterunków. @PWszyscy chcą żyć w bezpiecznym otoczeniu, ale nie chcą mieszkać blisko posterunku. @L@LDowiesz się więcej na ten temat klikając @183tutaj."
        }
    }

    message_company_orders {
        id: 87,
        
        size [30, 28]
        title {
            text: "Kompania - Rozkazy",
        }
        content {
            text: "Chcąc rozmieścić oddziały wystarczy kliknąć na nie, a następnie na miejsce, gdzie mają stanąć. Żołnierze sami podążą w tym kierunku. @PMożesz wydawać oddziałom następujące rozkazy:  @L@LZachować zwartą formację. @LW zwartej formacji żołnierze stoją tak blisko siebie, jak jest to możliwe. Gdy wydasz im ten rozkaz, zaatakują wroga jedynie wtedy, gdy znajdzie się w ich zasięgu. Ta formacja jest łatwym celem dla strzał przeciwnika, ale gdy stoi ramie w ramię jest silna w walce wręcz.   @L@LUtrzymać luźną formację. @LTa komenda może być wydana jedynie łucznikom i piechocie. Żołnierze w luźnej formacji mogą być rozmieszczeni na większym obszarze. Zaatakują jeśli wróg zbliży się do nich.  Ta formacja jest mniej narażona na strzały przeciwnika, ale nie stawi oporu atakowi piechoty. @L@LZaatakować nieprzyjaciela. @LPo tym rozkazie oddział zaatakuje najbliższego wroga. Atak trwa dopóki wróg nie polegnie, nie zostanie rozbity, nie odwołasz wojsk... lub dopóki ich morale się nie załamie i nie zawrócą do fortu. @L@LZetrzeć w pył. @LGdy wydasz ten rozkaz żołnierze zaatakują z wściekłością. Oddziały są wtedy najbardziej agresywne i nie odczuwają strachu. Brak jakiegokolwiek strachu może okazać się zgubny przy obronie, używaj więc tego rozkazu, gdy Twa armia ma przewagę liczebną nad armią wroga. @L@LSzarża. @LTen rozkaz może być wydany jedynie żołnierzom na rydwanach. Szarża na wroga rozbija jego formacje obronne i sprawia, że staje się łatwym łupem. Po wydaniu tego rozkazu żołnierze bezwzględnie zajeżdżają swe konie i osiągają znaczną prędkość na dużych dystansach. W końcu jednak konie muszą odpocząć i zwalniają, wydawaj więc ten rozkaz z rozwagą.   @L@LPowrócić do fortu. @LKliknij 'Powrócić do fortu', gdy żołnierze wykonali swoje zadanie i zwyciężyli wroga. W forcie mogą odpocząć przed następną walką. Jeśli ich morale jest niskie, to powrócą do fortu samowolnie.  @LChcąc rozkazać oddziałowi, by zaatakował wybranego wroga kliknij na niego.  Oddział podąży za nieprzyjacielem i zniszczy go, jeśli go nie odwołasz. @L@LAby dowiedzieć się więcej o wojnach w starożytnym Egipskich, kliknij @184tutaj."
        }
    }

    message_building_recruiter_academy {
        id: 88,
        
        size [30, 28]
        title {
            text: "Centrum rekrutacji i Akademia",
        }
        content {
            text: "Mężczyźni chętni do walki za miasto podążają do centrum rekrutacji. Na dodatkowe szkolenie mogą udać się do akademii. Zarówno centrum rekrutacji i Akademia potrzebują dostępu do dróg i siły roboczej.   @PCentrum rekrutacji działa w prosty sposób; mieszkańcy wpisują się na listę żołnierzy, @37batalion zapewnia im uzbrojenie i wszelkie potrzebne rzeczy. Chcąc wyposażyć żołnierza piechoty, centrum rekrutacji musi posiadać broń, czy to z importu od @47partnerów&handlowych, czy wykonaną przez @98kowala. Dla oddziałów na rydwanach, centrum rekrutacji potrzebuje rydwanów pochodzących od @98wytwórcy&rydwanów lub sprowadzonych z zagranicy. Ci, którzy marzą, aby zostać łucznikami, sami zaopatrują się w łuki i strzały. Centrum rekrutacji wyznacza również osoby odpowiedzialne za pobór do wojska i wysyła ich do miasta i na @85wieże. @PMarzący o sławie nowi żołnierze opuszczają centrum rekrutacji mając przy sobie jedynie potrzebne uzbrojenie, nic ponadto. Akademia uczy żołnierzy piechoty, łuczników i żołnierzy na rydwanach sztuki wojennej. Gdy ukończą kurs, podążą do fortów. @PJeśli w mieście nie ma akademii, żołnierze idą bezpośrednio z centrum rekrutacji do fortu. @PPonieważ centrum rekrutacji i akademia skupiają często zarówno ludzi bezwzględnie posłusznych władcy, jak i wszelką hołotę, mają negatywny wpływ na @56otoczenie. @L@LDowiesz się więcej o wojnie w starożytnym Egipcie klikając @184tutaj."
        }
    }

    message_building_grain_farm {
        id: 89,
        
        size [30, 28]
        title {
            text: "Farma Uprawy zboża",
        }
        content {
            text: "Zboże niczym nie różni się od żywności w mieście, lecz farma uprawia oprócz zboża jego produkt uboczny: słomę. Słoma służy jako wyściółka dla bydła na @360farmach&bydła i wykorzystywana jest w &479Zoo oraz jest jednym z surowców potrzebnych do wypalania @364cegieł. Słomę zbiera się równocześnie ze zbożem. Dostarczana jest bezpośrednio na farmy hodowlane, do cegielni i @4magazynów. @PSłomę zbiera się na polach razem z ziarnem.  Dostawca zawozi ją prosto do hodowli bydła, cegielni, ogrodów zoologicznych lub @4magazynów, podczas gdy jego współpracownicy dostarczają ziarno do spichlerza lub magazynu. @PFarma uprawy Zboża nie jest pożądanym sąsiadem i obniży wartość domostwa, jeśli znajdzie się ono w jej pobliżu. @PInne tematy, które mogą być przydatne to @45Żywność&i&Uprawa&roli, @2Bazary i @3Spichlerze. @L@LKliknij @185tutaj, a przeczytasz o zbożu w starożytnym Egipcie."
        }
    }

    message_building_fruit_vegetables_farm {
        id: 90,
        
        size [30, 28]
        title {
            text: "Farmy owocowe i warzywne",
        }
        content {
            text: "Farmy owocowe i warzywne dostarczają potrzebną miastu żywności i urozmaicają dietę mieszkańców. Oprócz zbóż Egipcjanie jedzą więc figi, owoce granatu, sałatę, itp.  @PFarmy owocowe i warzywne funkcjonują jak wszystkie inne farmy. Nie wytwarzają nic oprócz żywności. Sprawdź @45uprawę&roli, aby dowiedzieć się jak korzystać z farm. @PFarmy wymagają siły roboczej i dostępu do dróg. Farmy na terenach zalewowych zatrudniają siłę roboczą z @8obozów&pracy, więc upewnij czy stawiasz je blisko farmy. @L@LEgipcjanie jedli różne produkty, a ich kuchnia była bardzo wyszukana. Kliknij @187tutaj, a przeczytasz więcej na temat egipskiego menu."
        }
    }

    message_building_barley_flax_henna_farm {
        id: 91,
        
        size [30, 28]
        title {
            text: "Farmy lnu, jęczmienia i henny",
        }
        content {
            text: "Farmy lnu, jęczmienia i henny są trochę inne od farm @89zboża, @90owoców&i&warzyw. Farmy te nie wytwarzają żywności, ale surowce przetwarzane na cenne towary. Z jęczmienia robi się @96piwo, z lnu @60płótno a henna wykorzystywana jest w @470farbiarni. @PFarmy lnu, henny i jęczmienia powstają i funkcjonują tak, jak inne farmy. Mogą być umieszczone koło miejsc zalewowych. Poza nimi mogą istnieć na żyznych polach oznaczonych żółtymi kępami. Zanim założysz farmę w danym miejscu zobaczysz zieloną poświatę, jeśli wybrałeś odpowiednie miejsce. Farma musi przylegać do drogi i potrzebuje siły roboczej. Farmy na terenach zalewowych mają siłę roboczą z obozów pracy. Zanim założysz farmę przeczytaj o @45uprawie&roli.   @PPo zebraniu lnu, jęczmienia i henny transportuje się je do przetwórni (browar, tkalnia i farbiarnia). Tam robi się z nich końcowe produkty dla mieszkańców lub na sprzedaż @47za&granicę. Jeśli nie ma miejsca u przetwórcy, lub jeśli nie ma takowego w mieście, jęczmień, henna i len są składowane w @4magazynie.  @PWszystkie trzy farmy mają zły wpływ na @56wartość&pobliskich&ziem. @L@LWięcej na temat historii jęczmienia i uprawy roli dowiesz się klikając @185tutaj, a o zbiórce lnu w starożytnym Egipcie klikając @189tutaj. O uprawie henny dowiesz się więcej klikając @469tutaj."
        }
    }

    message_building_clay_pit {
        id: 92,
        
        size [30, 28]
        title {
            text: "Glinianka",
        }
        content {
            text: " Glinianki wytwarzają glinę, która może być formowana w @1wyroby&garncarskie lub wraz ze @89słomą przetwarzana na @364cegły. @PGlinianki muszą być rozmieszczone tak, by miały dostęp do drogi i siły roboczej. Muszą znajdować się blisko wody. @PGdy robotnicy wykopią dość gliny by napełnić wóz, glinianka wysyła dostawcę, aby ją rozwiózł. Dostawca próbuje zawieźć glinę do @364cegielni lub @1garncarzy. Jeśli żaden wytwórca nie potrzebuje surowca, to dostawca wiezie go do @4magazynu. Jeśli i ten go nie przyjmie, dostawca będzie tak długo czekał, aż znajdzie się w nim wolne miejsce. @PGlinianki są brzydkie i ciemne. Nikt nie chce obok nich mieszkać. @L@LStarożytni Egipcjanie wykorzystywali osady gliny pozostawiane przez Nil. Kliknij @190tutaj, a dowiesz się więcej o wartości tego surowca."
        }
    }

    message_building_gold_copper_mine {
        id: 93,
        
        size [30, 28]
        title {
            text: "Kopalnie złota i miedzi",
        }
        content {
            text: "Złoto i miedź są bardzo wartościowe. Miasto, które posiada żyłę tych metali jest szczęściarzem. Jeśli zobaczysz skały święcące w słońcu, kliknij klawiszem na struktury przemysłowe na panelu kontrolnym i wybierz surowce, a dowiesz się, czy posiadasz żyłę złota lub miedzi.  @PZłoto jest rzadkim i cennym surowcem. Złoto to @48pieniądze, a kopalnie złota pozwalają kuć własne monety. Inaczej niż inne surowce, złoto nigdy nie wędruje do @4magazynu, tylko bezpośrednio do @77pałacu, w którym przerabiane jest na debeny trafiające do skarbca. @G54 @L@LMiedź @LMiedź jest niemal tak cena jak złoto. Jest jednym z surowców, które możesz z zyskiem eksportować.  @PMiedź jest bardzo cenna przy wyrobie broni. Miasto potrzebuje @98broni, aby wyposażyć piechotę. Kliknij @52tutaj i przeczytaj o wojnie i pokoju. @L@LKopalnie muszą być budowane blisko skał, które zawierają drogocenne rudy. Potrzebują dostępu do dróg i siły roboczej, ale są głośnymi sąsiadami. @L@LStarożytni Egipcjanie cenili złoto i wydobywanie go było intratnym przedsięwzięciem. Kliknij @191tutaj, a dowiesz się więcej o złocie i jego zastosowaniach w starożytnym Egipcie."
        }
    }
    
    message_building_woodcutter_and_reed_gatherer {
        id: 94,
        
        size [30, 28]
        title { text: "Drwal i zbieracze trzciny" }
        content {
            text: "Drwale i zbieracze trzciny pozyskują surowce na użytek innych gałęzi przemysłu. Drewno posiada wiele zastosowań. Stolarze potrzebują drewna do budowy ramp i rusztowań, Wytwórcy rydwanów zbijają te pojazdy z drewna, a stocznie budują z niego okręty. Z trzciny wytwarza się papirus.  @PDrwale mogą mieszkać wszędzie, ale najlepiej jeśli mieszkają blisko zasobów drewna, co skraca im drogę do pracy. Drwale muszą mieć dostęp do drogi i lokalnej siły roboczej. Gdy budowa potrzebuje drewna, drwale idą po nie do lasu. @G58 @PZbieracze trzciny działają jak drwale. Powinni mieszkać blisko moczarów, które oznaczone są ciemną zielenią, z prześwitującymi paskami jaśniejszej zieleni i żółtych kęp. Potrzebują dostępu do dróg i siły roboczej. Gdy mają wszystko czego potrzebują, idą na bagna. @PStrzeż się, by nie wytracić zasobów. Jeśli powołasz zbyt wielu drwali ryzykujesz zniszczeniem lasów i pól trzcinowych. Zanim drzewa i trzcina odrosną przemysł odczuje zastój. @PDrewno jest jednym z najbardziej cenionych surowców w Egipcie. Nie zniszcz lasu, bo miasto straci źródło wielkiego bogactwa. Bagna nie powinny zostać też doszczętnie wytrzebione, choć niektórzy uzdrowiciele przypisują im wywoływanie malarii.   @L@LKliknij @192tutaj, a dowiesz się więcej o znaczeniu drewna w starożytnym Egipcie.  Kliknij @188tutaj, a dowiesz się o wykorzystaniu trzciny."
        }
    }

    message_building_stone_quarries {
        id: 95,
        
        size [30, 28]
        title {
            text: "Kamieniołomy",
        }
        content {
            text: "Kamieniarze ciosają wielkie bloki skalne w wielu kamieniołomach: @L@PKamieniołom skalny @PKamieniołom wapienia @PKamieniołom granitu @PKamieniołom piaskowca @L@LJeśli w pobliżu miasta są skały, to możesz zbudować kamieniołomy i wydobywać kamień. Jednak upewnij się, że surowiec z tych kamieniołomów będzie miał wartość przemysłową. Niektóre skały nie są zbyt obfite w surowiec i stanowią wyłącznie przeszkodę w budowie dróg szpecąc krajobraz. Kliknij na temat struktury przemysłowe i sprawdź listę dostępnych surowców. Lista pokazuje, jaki jest to rodzaj kamienia, i czy w ogóle może być on wydobywany. @PMusisz budować kamieniołomy przylegające do skał. Gdy wybierzesz właściwe miejsce zobaczysz zieloną poświatę kamieniołomu. Jeśli miejsce jest niewłaściwe będzie to czerwony blok. @PKamień nie może być przetwarzany w inne produkty. Jest jednak potrzebny na budowach. @PKamieniołomy u zboczy skał mogą się zawalić. Upewnij się, że blisko kamieniołomów jest @81biuro&architekta, aby zapobiec nieszczęściu. @PKamieniołomy potrzebują robotników i dostępu do dróg, aby funkcjonować. Ponieważ panuje w nich nieustanny huk, są źle widzianym sąsiadem.  @L@LKamieniołomy w starożytnym Egipcie pochłaniały wiele siły roboczej i nakładów pracy. Dowiesz się więcej, klikając @193tutaj."
        }
    }

    message_building_brewery {
        id: 96,
        
        size [30, 28]
        title {
            text: "Browar",
        }
        content {
            text: "Browary warzą piwo z jęczmienia.   @PChcąc zacząć proces warzenia piwa browary muszą mieć dostęp do dróg, siły roboczej i zapasów jęczmienia. @91Farmy&jęczmienia zbierają ten surowiec, choć może on być również importowany od @47partnerów&handlowych. @PBrowar posiadając surowiec może warzyć piwo. Po zakończeniu procesu przewoźnik zawozi piwo do @74karczmy. Jeśli żadna karczma nie potrzebuje piwa, przewoźnik transportuje je do @4magazynu, skąd może być ono odbierane przez @2kupców&bazarowych lub odsprzedane @47z&zyskiem. Piwo jest produktem, którego żądają mieszkańcy zanim jeszcze zaczną ulepszać swoje @56domostwa.  @PPiwo jest potrzebne też do organizowania @29festiwali.  @L@LKliknij @194tutaj, a dowiesz się więcej o piwie w Egipcie."
        }
    }

    message_building_papyrus_maker {
        id: 97,
        
        size [30, 28]
        title {
            text: "Papiernia",
        }
        content {
            text: "Papiernia rozgniata trzcinę i robi z niej papirus. @PPotrzebuje siły roboczej, dostępu do dróg i @94zapasów&surowca. Papiernia może przechowywać zapasy trzciny, aby móc produkować między dostawami. @PGdy belka papirusu jest gotowa, dostawca przenosi ją do @68szkoły, @70biblioteki lub do @4magazynu. Tutaj może być on @47wymieniany z zyskiem na inne towary. @G69 @PMieszkańcy królestwa nie chcą mieszkać blisko papierni.  @L@LAby dowiedzieć się więcej o wytwarzaniu papirusu w starożytnym Egipcie, kliknij @195tutaj."
        }
    }

    message_building_weapongsmith_and_chariot_maker {
        id: 98,
        
        size [30, 28]
        title {
            text: "Kowal i wytwórca rydwanów",
        }
        content {
            text: "Kowale i wytwórcy rydwanów produkują uzbrojenie dla wojska.  @PUżywając miedzi z @93kopalni lub z @47importu, kowale kują broń. Gotową broń dostarczają do @88centrum&rekrutacji, gdzie wyposaża się w nią @37piechotę. Jeśli centrum posiada zapas broni, lub jeśli miasto nie posiada centrum rekrutacji, broń odsyła się do @4Magazynu. @PWytwórca rydwanów używa drewna od @94drwala lub z @47wymiany&handlowej. Wysyła gotowe rydwany do centrum rekrutacji, aby wyposażyć @37żołnierzy&na&rydwanach. Jeśli centrum rekrutacji posiada rydwany lub jeśli miasto nie posiada centrum rekrutacji, rydwany są odsyłane do magazynu. @PZarówno kowale jak i wytwórcy rydwanów potrzebują dostępu do dróg i siły roboczej. Nikt nie chce blisko nich @56mieszkać. @PDowiesz się więcej o uzbrojeniu w starożytnym Egipcie klikając @196tutaj."
        }
    }

    message_building_jeweler_and_luxury_goods {
        id: 99,
        
        size [30, 28]
        title {
            text: "Jubiler i towary luksusowe",
        }
        content {
            text: "Posiadając zapasy @361kamieni&szlachetnych jubilerzy wytwarzają biżuterię i przedmioty luksusowe. Kamienie szlachetne mogą być wydobywane na miejscu lub pochodzić z @47importu.  @PJubilerzy potrzebują dostępu do dróg i siły roboczej aby funkcjonować. Mają jednak zły wpływ na @56otoczenie.  @PBiżuteria nie stanowi dobrego towaru na eksport. Zbytnio rosną koszty przy transporcie aby było to opłacalne. Chociaż możesz wiele zapłacić za biżuterię z importu, nie otrzymasz podobnej ceny chcąc ją sprzedawać. @PBiżuteria jest tylko jednym z luksusowych towarów, których pożądają mieszkańcy. Bogaci domagają się, byś im ją zapewnił. @L@LStarożytny Egipt był znany ze swego bogactwa, luksusu i @382biżuteri. Aby dowiedzieć się więcej o innych luksusowych towarach w starożytnym Egipcie, kliknij @197tutaj."
        }
    }

    message_population_milestone_100 {
        id: 100,
        
        size [30, 20]
        title { text: "Wskaźnik liczby ludności" }
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        content { text: "We wsi mieszka 100 ludzi." }
    }

    message_population_milestone_500 {
        id: 101,
        
        size [30, 20]
        title { text: "Wskaźnik liczby ludności" }
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        content { text: "Miasto ma teraz 500 mieszkańców." }
    }

    message_population_milestone_1000 {
        id: 102,
        type: 2,
        
        size [30, 20]
        title { text: "Wskaźnik liczby ludności" }
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        video { text: "@17" }
        content { text: "W mieście zamieszkało 1000 ludzi." }
    }
    message_population_milestone_2000 {
        id: 103,
        type: 2,
        
        size [30, 20]
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        title { text: "Wskaźnik liczby ludności" }
        video { text: "@17" }
        content { text: "Posiadając 2000 mieszkańców miasto zaczyna być zauważane w kraju." }
    }
    message_population_milestone_3000 {
        id: 104,
        type: 2,
        
        size [30, 20]
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        title { text: "Wskaźnik liczby ludności" }
        video { text: "@17" }
        content { text: "Miasto po raz pierwszy w historii osiąga 3000 ludności." }
    }
    message_population_milestone_5000 {
        id: 105,
        type: 2,
        
        size [30, 20]
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        title { text: "Wskaźnik liczby ludności" }
        video { text: "@18" }
        content { text: "Miasto robi się tłoczne. Mieszka w nim 5000 ludzi." }
    }
    message_population_milestone_10000 {
        id: 106,
        type: 2,
        
        size [30, 20]
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        title { text: "Wskaźnik liczby ludności" }
        video { text: "@18" }
        content { text: "10000 mieszkańców stawia miasto w egipskiej czołówce." }
    }
    message_population_milestone_15000 {
        id: 107
        type: 2
        
        size [30, 20]
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        title { text: "Wskaźnik liczby ludności" }
        video { text: "@18" }
        content { text: "Nieliczne miasta mogą się równać z Twoim, gdzie mieszka już 15000 osób." }
    }
    message_population_milestone_20000 {
        id: 108,
        type: 2,
        
        size [30, 20]
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        title { text: "Wskaźnik liczby ludności" }
        video { text: "@19" }
        content { text: "Inne miasta z zachwytem patrzą na populację Twojego miasta wynoszącą 20000 osób." }
    }
    message_population_milestone_25000 {
        id: 109,
        type: 2,
        
        size [30, 20]
        image { pack:PACK_UNLOADED, id: 16, offset: 16, pos [15, 15] }
        title { text: "Wskaźnik liczby ludności" }
        video { text: "@19" }
        content { text: "Zaczynałeś od kilku przybyszy, a teraz miasto rozrosło się do 25000!" }
    }

    message_the_control_panel {
        id: 110,
        
        size [30, 20]
        title { text: "Panel kontrolny"  }
        content {
            text: "Ten panel daje dostęp do wszystkich budowli, które możesz zbudować. Najlepszym sposobem poznania jego działania jest klikanie na poszczególne przyciski. No dalej, niczego nie zepsujesz! Jeśli pomoc myszy jest włączona (pod 'Pomoc' na pasku menu), najedź kursorem na ikonę, by zobaczyć jej krótki opis. Bardziej szczegółowe omówienie każdego tematu w Faraonie znajduje się w 'Pomocy' na pasku menu."
        }
    }

    message_fire_in_the_city {
        id: 111,
        type: 2,
        message_type: 1,
        
        size [30, 20]
        urgent: 1,
        title { text: "Ogień w mieście" }
        content {
            text: "Płomienie niszczą część miasta. Kliknij na 'Nakładkę: Zagrożenie', aby zobaczyć gdzie może wybuchnąć kolejny pożar. Buduj struktury gaśnicze blisko tych miejsc"
        }
    }

    message_collapsed_building {
        id: 112
        type: 2
        message_type: 1
        
        size [30, 20]
        urgent: 1
        title { text: "Zawalenie się budynku" }
        content {
            text: "Bez właściwej opieki architektów pewne wielkie budynki w mieście zawalą się. Kliknij na 'Nakładkę: Zagrożenia' aby zobaczyć, które budynki są zagrożone i zbuduj blisko nich biuro architekta."
        }
    }

    message_ship_aground {
        id: 114,
        type: 2,
        
        size [30, 20]
        title { text: "Okręt na mieliźnie" }
        content { text: "Część kapitanów zdobywa szlify ucząc się o równinach zalewowych w przykry sposób, gdy ich statki wpadają na mieliznę." }
    }

    message_out_of_money {
        id: 115,
        
        size [30, 20]
        title { text: "Brak pieniędzy" }
        content { text: " Skarbiec jest pusty.  Dostaniesz pieniądze, ale nikt nie wspomoże Cię nigdy więcej. Użyj tej pożyczki na właściwe inwestycje." }
    }

    message_debt_again {
        id: 116,
        
        size [30, 20]
        title { text: "Znów brak pieniędzy!" }
        content { text: "Zaprzepaściłeś szansę, skarbiec świeci pustkami. Możesz wydać do 5000 debenów więcej, ale Twój dług rośnie!" }
    }

    message_out_of_money_again {
        id: 117,
        
        size [30, 20]
        title { text: "Koniec pieniędzy!" }
        content { text: "Skarbiec jest pusty. Tym razem Twój władca Ci pomoże, ale nie zdarzy się to już nigdy więcej." }
    }

    message_wrath_of_the_emperor {
        id: 118,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Gniew Władcy" }
        video { text: "@12" }
    }

    message_attack_called_off {
        id: 120,
        type: 2,
        
        size [30, 20]
        title { text: "Atak odwołany" }
        content {
            text: "Otrzymałem nowe rozkazy. Mówią, że odzyskałeś poważanie wśród miast egipskich, a zniszczenie Cię nie jest już konieczne. Żegnam Cię...na razie. "
        }
    }
    message_debt_anniversary {
        id: 121,
        
        size [30, 20]
        urgent: 1,
        title { text: "Kolejny dług" }
        content {
            text: "Twój skarbiec wciąż świeci pustkami. Każdego roku długi szarpią Twoją reputację i @35wskaźnik&królestwa. Może powinieneś powiększyć swą wiedzę o @48pieniądze."
        }
    }

    message_barbarians_attack {
        id: 122
        type: 2
        message_type: 7
        
        size [30, 20]
        urgent: 1,
        title { text: "Atak barbarzyńców!" }
        video { text: "smk\\Spy_Barbarian.smk" }
    }

    message_legion_attacks {
        id: 123
        type: 2
        message_type: 7
        
        size [30, 20]
        urgent: 1,
        title { text: "Atak legionu" }
    }

    message_distant_battle {
        id: 124
        type: MESSAGE_ARCH_MESSAGE
        message_type: MESSAGE_TYPE_DISTANT_BATTLE
        
        title { text: "Odległa bitwa" }
        video { text: "@10" }
        content { text: "xxxx see eventmsg.txt" }
    }

    message_enemies_closing {
        id: 125
        type: 2
        
        size [30, 20]
        title { text: "Nadciąga wróg" }
        video { text: "@10" }
        content { text: "xxxx see eventmsg.txt" }
    }

    message_enemies_at_the_door {
        id: 126
        type: 2
        
        size [30, 20]
        urgent: 1
        title { text: "Wróg u bram miasta" }
        video { text: "@10" }
        content { text: "xxxx see eventmsg.txt" }
    }

    // OG Pharaoh_MM.eng invasion warning shells: title and text come from the event phrases.
    message_invasion_enemy_near {
        id: 113
        type: 2
        size [30, 20]
        urgent: 1
        video { text: "@12" }
    }

    message_invasion_enemy_far {
        id: 119
        type: 2
        size [30, 20]
        video { text: "@12" }
    }

    message_invasion_egypt_near {
        id: 127
        type: 2
        size [30, 20]
        video { text: "@11" }
    }

    message_invasion_egypt_mid {
        id: 128
        type: 2
        size [30, 20]
        video { text: "@11" }
    }

    message_invasion_egypt_far {
        id: 129
        type: 2
        size [30, 20]
        video { text: "@11" }
    }

    message_attack_alert {
        id: 133
        type: 2
        message_type: 7
        size [30, 20]
    }

    message_template_request {
        id: 130,
        type: 2
        message_type: 2
        size [30, 20]
        title { text: "Prośba faraona" }
        content { text: "" }
    }

    // Shared shell for city_message_post_full eventmsg (title/body from event phrases).
    message_template_general {
        id: 131,
        type: 2
        message_type: 0
        size [30, 20]
        title { text: "" }
        content { text: "" }
    }

    message_land_trade_problem {
        id: 264
        type: 2
        message_type: 0
        size [30, 20]
        video { text: "@14" }
        title { text: "" }
        content { text: "" }
    }

    message_sea_trade_problem {
        id: 265
        type: 2
        message_type: 0
        size [30, 20]
        video { text: "@13" }
        title { text: "" }
        content { text: "" }
    }

    // OG MESSAGE_TEMPLATE_GIFT: title and text come from the gift phrases; the dialog shows the
    // message's reply buttons (accept / later / refuse).
    message_template_gift {
        id: 132
        type: 2
        message_type: 2
        size [30, 20]
        title { text: "" }
        content { text: "" }
    }

    // OG MESSAGE_TRADE_CITY_UNDER_SIEGE / MESSAGE_DISTANT_BATTLE_REQUEST: troop requests, a city asks
    // for help or Pharaoh calls the legions to a distant battle; texts from the event phrases.
    message_trade_city_under_siege {
        id: 266
        type: 2
        message_type: 0
        size [30, 20]
        title { text: "" }
        content { text: "" }
    }

    message_distant_battle_request {
        id: 272
        type: 2
        message_type: 0
        size [30, 20]
        title { text: "" }
        content { text: "" }
    }

    // OG MESSAGE_CITY_SAVED (MM 262) / MESSAGE_DISTANT_BATTLE_WON (MM 263): texts from the event phrases.
    message_template_city_saved {
        id: 262
        type: 2
        message_type: 0
        size [30, 20]
        video { text: "@1" }
        title { text: "" }
        content { text: "" }
    }

    message_template_distant_battle_won {
        id: 263
        type: 2
        message_type: 0
        size [30, 20]
        video { text: "@2" }
        title { text: "" }
        content { text: "" }
    }

    // OG MESSAGE_CITY_FELL_TO_ENEMY (MM 338): an Egyptian city taken by the enemy; texts from the event phrases.
    message_template_city_fell_to_enemy {
        id: 338
        type: 2
        message_type: 0
        size [30, 20]
        video { text: "@8" }
        title { text: "" }
        content { text: "" }
    }

    // OG MESSAGE_CITY_CONQUERED (MM 339): a foreign city conquered by Egypt; texts from the event phrases.
    message_template_foreign_city_conquered {
        id: 339
        type: 2
        message_type: 0
        size [30, 20]
        video { text: "@9" }
        title { text: "" }
        content { text: "" }
    }

    // OG MESSAGE_EARTHQUAKE: title and text come from the event phrases, param2 is the first tile.
    message_earthquake {
        id: 261
        type: 2
        message_type: 1
        size [30, 20]
        urgent: 1
        title { text: "" }
        content { text: "" }
    }

    message_wrath_of_bast_3 {
        id: 134,
        type: 2,
        
        size [30, 20]
        title { text: "Gniew Bastet" }
        video { text: "@20" }
        content { text: "Biada Ci!  Bastet jest wzburzona Twoim lekceważeniem.  Aby Ci pokazać, że bez składania jej hołdów mieszkańcy miasta nie będą zdrowi, wypełniła rzekę krwią." }
    }

    message_city_unemployment {
        id: 135,
        type: 2,
        
        size [30, 20]
        title { text: "Bezrobocie w mieście" }
        content { text: "Nie dla wszystkich wystarcza pracy. Jeśli nie stworzysz nowych miejsc pracy, bezrobotni zejdą na drogę przestępstwa lub gdzie indziej poszukają szczęścia." }
    }

    message_employees_needed {
        id: 136,
        
        size [30, 20]
        title { text: "Potrzebni ludzie do pracy" }
        content { text: "Masz zbyt mało ludzi do pracy. Jeśli szybko nie znajdziesz nowych robotników, ucierpi na tym miasto i jego usługi, a produkcja zatrzyma się." }
    }

    message_common_festival {
        id: 137,
        
        size [30, 20]
        title { text: "Festiwal" }
        content { text: "Każdy docenia możliwość wcześniejszego skończenia pracy i chwili wytchnienia na placu festiwalowym, a wybrany przez ciebie bóg zauważa twój miły gest." }
    }

    message_lavish_festival {
        id: 138,
        
        size [30, 20]
        title { text: "Wielki festiwal" }
        content { text: "Rozpoczyna się całodzienny festiwal. Ludzie z całego miasta podążają na plac w świetnych nastrojach. Bóstwo miasta doceni Twój gest." }
    }

    message_grand_festival {
        id: 139,
        
        size [30, 20]
        title { text: "Ogromny festiwal" }
        content { text: "Nadszedł długo oczekiwany dzień festiwalu! Wszyscy zbierają się na placu, gdzie znajdą darmowe piwo i dobrą rozrywkę. Bóstwa są bardzo zadowolone." }
    }

    message_wrath_of_osiris {
        id: 140
        type: 2
        
        size [30, 20]
        title { text: "Gniew Ozyrysa" }
        video { text: "@24" }
        content { text: "Ozyrys nie znosi braku szacunku. Jeśli go szybko nie udobruchasz, za rok zamiast wylewu Nilu będzie susza." }
    }

    message_wrath_of_ptah {
        id: 141
        type: 2
        
        size [30, 20]
        title { text: "Gniew Ptaha" }
        video { text: "@22" }
        content { text: "Sprowokowałeś gniew Ptaha! W Twoim mieście nie ma wprawdzie przemysłu, na który mogłaby spaść klątwa. Ale strzeż się Ptaha, gdy zaczniesz wydobywać kamienie." }
    }
    
    message_wrath_of_ptah_2 {
        id: 142
        type: 2
        
        size [30, 20]
        title { text: "Gniew Ptaha" }
        video { text: "@22" }
        content { text: "Ptah karze Twoje zarozumialstwo. Myślałeś, że możesz posiadać przemysł nie oddając mu czci? Żeby Cię ostrzec, zniszczył niektóre budynki przemysłowe" }
    }

    message_wrath_of_seth_noeffect {
        id: 143
        type: 2
        
        size [30, 20]
        title { text: "Gniew Setha" }
        video { text: "@21" }
        content { text: "Miasto uniknęło gniewu Setha, bo nie posiada wojsk, które mógłby zniszczyć. Uważaj, prowokując gniew boga Zniszczenia możesz stracić wszystko!" }
    }

    message_wrath_of_bast {
        id: 144,
        type: 2,
        
        size [30, 20]
        title { text: "Gniew Bastet" }
        video { text: "@20" }
        content { text: "Złe wieści! Ponieważ miasto zaniedbało Bastet, bóstwo domu, zrównała ona z ziemią wiele pięknych domostw!" }
    }
    message_blessing_from_ptah {
    id: 145,
        type: 2,
        
        size [30, 20]
        title { text: "Łaska Ptah" }
        video { text: "@22" }
        content { text: "Ptah zaglądnął do magazynów. Gdyby brakowało Ci kamieni szlachetnych, wyrobów garncarskich, lnu, płótna lub biżuterii - uzupełniłby je." }
    }
    message_wrath_of_osiris_2 {
        id: 147
        type: 2
        
        size [30, 20]
        title { text: "Gniew Ozyrysa" }
        video { text: "@24" }
        content { text: "O nieszczęsny dniu!  Nie okazując należytego szacunku Ozyrysowi, rozgniewałeś go, za co zostaniesz ukarany plagą szarańczy, która pożre Twe uprawy." }
    }
    message_wrath_of_ptah_4 {
        id: 148,
        type: 2,
        
        size [30, 20]
        title { text: "Gniew Ptah" }
        video { text: "@22" }
        content {
            text: "Ptah jest rozsierdzony tym, że nie chcesz sławić jego imienia.  Zsyła za to na mieszkańców Twego miasta plagę żab, by uprzykrzyć im życie."
        }
    }

    message_hailstorm_wrath_of_seth {
        id: 149
        type: 2
        
        size [30, 20]
        title { text: "Gniew Seta" }
        video { text: "@21" }
        content { text: "Rozwścieczony tym, że nie chcesz oddawać mu czci, Set zsyła na Twe miasto straszliwy grad." }
    }

    message_farming {
    id: 150,
        
        size [30, 20]
        image { id: 81, pos [15, 15] }
        title { text: "Uprawa roli" }
        subtitle { text: "Historia" }
        content {
            text: " Uprawa roli byłą podstawą gospodarki Egiptu. @47Handel dostarczał państwu nowe towary. @L@LNiezwykle ważne dla właściwej uprawy roli były wylewy Nilu. Każdego roku Nil wylewał i użyźniał glebę. Po ustąpieniu wód ludzie mogli liczyć na bogate plony i wiele żywności. W latach suchych, kiedy Nil nie wylewał, Egipt był nawiedzany przez głód, a czasami powodowało to upadki władzy. @L@LAby wykorzystać wylewy budowano zapory, które zatrzymywały wodę. Gdy Nil ustępował, zatrzymane wody wolno wsiąkały w glebę i wzbogacały ją. Po sześciu tygodniach rolnicy otwierali zapory i spuszczali resztę wody, a gleba stawała się miękka. Zanim można było ją uprawiać musiała trochę podeschnąć. @L@LZbiory przechowywano w @5spichlerzach. Żywność na eksport, dopóki nie załadowano jej na barki, była przechowywana w @6magazynach.  @L@LWłaściciele majątków zatrudniali robotników. Uprawa roli nie była łatwa, a większość prac wykonywano ręcznie. Narzędzia były proste: motyka, pług ręczny i sierp. Czasami zaprzęgano woły, aby łatwiej było wzruszyć ziemię. @L@LUprawa roli dawała zarówno surowce, jak i żywność. @185Zboże&i&jęczmień, @189len, z którego wytwarzano @398płótno były najważniejszymi produktami roli. @L@LRolnictwo stanowiło również integralną część życia po śmierci"
        }
    }

    message_industry {
        id: 151,
        
        size [30, 20]
        image { id: 82, pos [15, 15] }
        title { text: "Przemysł" }
        subtitle { text: "Historia" }
        content {
            text: "Za czasów Starego Państwa rzemieślnicy wędrowali z domów do większych, wyspecjalizowanych warsztatów. Każdy warsztat specjalizował się w innym produkcie i funkcjonował podobnie jak współczesna linia produkcyjna. Każdy pracownik był odpowiedzialny za poszczególny odcinek wykonanej pracy. Narzędzia, których używali pracownicy były własnością miasta, tak jak własnością miasta były surowce. Rzemieślnicy dostawali pensje płacone im zazwyczaj w naturze: żywności i potrzebnych towarach. @L@LEgipski przemysł kwitł i wytwarzał wiele dóbr. Egipcjanie mogli znaleźć zatrudnienie jako @198garncarze, @398tkacze, jubilerzy, @389stolarze, jak również piekarze i @194browarnicy."
        }
    }
    message_housing {
        id: 152,
        
        size [30, 20]
        image { id: 83, pos [15, 15] }
        title { text: "Domostwa" }
        subtitle { text: "Historia" }
        content {
            text: "Egipcjanie budowali domy z cegły, drewna, gliny i kamieni. Domostwa miały różne rozmiary i hołdowały wielu stylom. Ich wielkość zależała od bogactwa właścicieli. Na wsi budowano proste ceglane chaty lub dwuizbowe lepianki. W tłocznych miastach, aby zaoszczędzić miejsca stawiano wielopiętrowe domy. Robotnicy mieszkali w domach z cegły, które miały od 3 do 7 pokoi. @L@LBogatsi mieszkańcy posiadali wielkie, a niekiedy wręcz olbrzymie domy. Wysocy urzędnicy zamieszkiwali rezydencje, które miały czasami 60-70 pomieszczeń ze wzmacnianymi drewnianymi kolumnami stropami. Najbardziej luksusowe domy należały do @175Farona.  @L@LEgipskie Miasta rozrastały się dość swobodnie i w większości nie były planowane. Przykładem dokładnie zaprojektowanego miasta jest Deir el-Medina. @L@LWiększość egipskich miast była otoczona murami. Dowiesz się więcej o strukturach obronnych, klikając @182tutaj."
        }
    }
    message_roads {
        id: 153,
        
        size [30, 20]
        image {
            id: 84,
            pos [15, 15]
        }
        title {
            text: "Drogi",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Główną drogą Egiptu był @157Nil. Łodzie wszelkich rozmiarów i kształtów transportowały ludzi, towary i surowce. Starożytni Egipcjanie oczywiście korzystali też z innych dróg. Nie były one brukowane, a w większości miast wiły się i zakręcały. Tylko gdzieniegdzie, np. w Deir el-Medina, zostały one wcześniej zaprojektowane. @L@LNiektóre szlaki handlowe opierały się na niebrukowanych drogach, które były niebezpieczne dla samotnych wędrowców. Więcej na temat zagrożeń handlu dowiesz się klikając @177tutaj."
        }
    }
    message_irrigation {
        id: 154,
        
        size [30, 20]
        image {
            id: 27,
            pos [15, 15]
        }
        title {
            text: "Nawadnianie",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipcjanie powiększali areały uprawne poprzez nawadnianie. Sieć kanałów zaczęto budować już za czasów 10 dynastii, około 2000 roku przed Chrystusem. Niektóre kanały były używane jako szlaki transportowe. Pozwalały w lepszy sposób wykorzystać rzekę, transportując życiodajne osady na dalej położone tereny. @L@LDo ręcznego kopania kanałów zmuszani byli rolnicy. Musieli też nawadniać ziemię przenosząc wodę wiadrami, a była to katorżnicza praca.  @L@LPod koniec 18-tej dynastii (około 1300 roku p.n.e.), zostały wprowadzone platformy wodne. Przywędrowały one prawdopodobnie z Mezopotamii, gdzie używano ich od 2370 roku przed Chrystusem. W Egipcie nazwano je Shadufami. Umieszczony na brzegu rzeki shaduf składał się z długiej belki obracającej się na podporze. Jeden z końców belki obciążano cegłami, na drugim zaś umieszczano wiadro. Napełnione wodą wiadro wędrowało po okręgu i woda wylewana była do rynny, którą spływała na dalsze pola. @L@LWprowadzenie shadufa zwiększyło o 15 procent obszary uprawne. Również w związku z tym, że ziemie nawadniane tym sposobem nie stały pod wodą, można było z nich zebrać nawet dwa plony w roku."
        }
    }
    message_tutorial_labor {
        id: 155
        type: 2
        
        size [30, 20]
        image { id: 85, pos [15, 15] }
        title { text: "Siła robocza" }
        subtitle { text: "Historia" }
        content { text: "W starożytnym Egipcie najcięższe prace wykonywali rolnicy. Uprawiali ziemię, zbierali zboże. Podczas wylewu Nilu zmuszano ich do pracy na rzecz kraju, przede wszystkim przy budowie piramid. Musieli też naprawiać miejskie budynki, @153drogi i @154kanały. @L@LOprócz tego, że wykonywali najcięższe prace, byli też strasznie wykorzystywani. Typowy dzień pracy trwał osiem godzin z przerwą na śniadanie. Wolne były tylko niedziele. Prace przerywano jedynie na czas festiwali. Robotnicy mogli brać wolne z powodu choroby i śmierci najbliższych. @L@LŚciśle dokumentowano obecność tak jak jej powody. Niektóre z nich prawdopodobnie nie byłyby akceptowane w dzisiejszych czasach. Na przykład robotnik nie przyszedł do pracy, bo postanowił popić sobie z kolegą. @L@LWbrew powszechnej opinii niewolnicy rzadko byli zatrudniani przy pracach publicznych. Niekiedy wykorzystywano ich w kamieniołomach, ale głównie służyli w domostwach. @L@LŹle traktowani robotnicy mogli ogłosić strajk. Podczas rządów Ramzesa około 1152 roku p.n.e., robotnicy w Deir el-Medina praktycznie zaprzestali pracy, aby zaprotestować przeciw spóźnionym wypłatom. Ich strajk powiódł się, a wypłaty zostały zwiększone." }
    }
    message_clean_water {
        id: 156
        
        size [30, 20]
        image { id: 86, pos [15, 15] }
        title { text: "Studnie i woda z dostawy", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Dostarczanie wody pitnej ludności było nie lada wyzwaniem w starożytnym Egipcie. Głównym źródłem wody był Nil i pito z niego wodę na co dzień. Oprócz tego było kilka oaz, lecz poza tym ziemia była sucha. @L@LAby magazynować wodę budowano cysterny, lecz stać na to było tylko bogate domy. Tragarze wody przynosili ją wiadrami i napełniali cysterny. @L@LEgipcjanie byli mistrzami w kopaniu studni. Robotnicy musieli się często przebijać przez 100 metrów litej skały, aby zapewnić wodę pracującym w Gizie. Większość studni była pokryta z wierzchu pokrywą. Z niej schodzono w dół do lustra wody i czerpano ją wiadrami."
        }
    }
    message_nile {
        id: 157,
        
        size [30, 20]
        image {
            id: 87,
            pos [15, 15]
        }
        title {
            text: "Nil",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipska cywilizacja nie mogłaby istnieć bez Nilu. Na obszarach pozbawionych opadów deszczu Nil dostarczał wodę pitną i pod uprawy. Wylewając z brzegów w dość równych odstępach czasu nawadniał ziemię. @L@LZnaczenie tych wylewów było ogromne i starożytni Egipcjanie poświęcali im wiele uwagi. Nil przywracał życie glebie i przez to miał wielki wpływ na wiarę w życie po śmierci.  @L@LEgipski kalendarz był podzielany na okresy nazwane od stanów wody w Nilu. Stan, gdy Nil występował z brzegów nazywany był akhet. Działo się tak z powodu corocznych monsunów u źródeł Niebieskiego Nilu na Nizinie Etiopskiej. Stan zagrożenia, albo proyet, mijał gdy ziemia wynurzała się z wody. Czas żniw nastawał, gdy Nil ustępował."
        }
    }
    message_dentistry {
        id: 158,
        
        size [30, 20]
        image { id: 88, pos [15, 15] }
        title { text: "Dentyści" }
        subtitle { text: "Historia" }
        content {
            text: "Leczenie zębów było jedną z wielu dziedzin, którymi mógł się zajmować lekarz w starożytnym Egipcie. Szczątki dawnych Egipcjan wskazują, że dentyści toczyli z góry przegraną walkę. Próchnicy sprzyjał wszechobecny piasek. Wciskał się wszędzie, także do jedzenia, a ciągłe zgrzytanie piaskiem w zębach szybko je ścierało. Starte zęby często prowadziły do ropni, które mogły spowodować wypadnięcie zęba, a nawet śmierć. @L@LPapirusy medyczne szczegółowo opisują, jak dentyści radzili sobie z konkretnymi dolegliwościami. Na przykład gdy ząb wypadł, dentysta przywiązywał go do sąsiedniego złotym lub srebrnym drutem. Istnieje nawet przepis na wypełnienia z mieszanki żywicy i malachitu, ale archeolodzy nie znaleźli zębów z zachowanymi plombami. @L@LArcheolodzy odkryli przyrządy, które ich zdaniem służyły za szczoteczki do zębów. Jak dotąd nikt nie doniósł o znalezieniu starożytnej egipskiej nici dentystycznej."
        }
    }
    message_apothecary {
        id: 159,
        
        size [30, 20]
        image {
            id: 89,
            pos [15, 15]
        }
        title {
            text: "Apteki",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Lecznicze i aptekarskie praktyki starożytnych Egipcjan są dobrze udokumentowane. Religia odgrywała w leczeniu chorób kluczową rolę, a większości zaleconych kuracji towarzyszyły modlitwy lub zaklęcia. Papirusy medyczne opisują konkretne lekarstwa, z których część wydaje się nam dość niezwykła. Na przykład na niestrawność rozgniatano ząb wieprza i wkładano go do czterech słodkich ciastek. Chory miał zjadać jedno dziennie, po czym niestrawność powinna ustąpić. Lek na łysienie wymagał mieszanki z kręgu gawrona, spalonego oślego kopyta i sadła czarnego węża."
        }
    }
    message_medicine {
        id: 160,
        
        size [30, 20]
        image {
            id: 90,
            pos [15, 15]
        }
        title {
            text: "Medycyna",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Zawsze i wszędzie zawód lekarza wiązał się zarówno z wieloma zaszczytami jak i z biurokracją. Także w starożytnym Egipcie lekarze tworzyli hierarchiczną społeczność, obejmującą takie stanowiska jak doktor, inspektor, nadzorca i mistrz. Na samym szczycie owej hierarchii stał Przełożony Nauk Lekarskich Północy i Południa. @L@LLekarze zdobywali wiedzę poprzez studia nad wewnętrznymi organami zwierząt, a także poprzez wnikliwe obserwacje czynności poszczególnych narządów. Medycyna była oddzielona od obrzędów pogrzebowych. @L@LZdrowie było częścią koncepcji 'metu'. Serce stanowiło centrum ciała, a wszelkie jego organy połączone były z nim poprzez 'metu', czyli kanały. Całe ciało stanowiło 'metu'. Choroba atakowała wtedy, gdy jedna z części składowych 'metu' została zablokowana. @L@LAby wyleczyć chorobę, lekarze zapisywali lekarstwa wraz z modlitwą. Aby dowiedzieć się więcej o tych praktykach poczytaj o @159aptekach. @L@LEgipcjanie chorowali na polio, wietrzną ospę, zapalenie płuc, malarię i inne drobniejsze schorzenia. Często cierpieli również na choroby wywołane pasożytami."
        }
    }
    message_embalmers {
        id: 161,
        
        size [30, 20]
        image {
            id: 23,
            pos [15, 15]
        }
        title {
            text: "Balsamowanie zwłok",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Jednym ze znaków szczególnych egipskiej kultury było balsamowanie zwłok. Po śmierci dusza, zwana Ka, na dalsze życie wieczne chroniła się w doczesnych szczątkach zmarłego. Podczas balsamowania ciało najpierw myto w Nilu, co stanowiło symbol odrodzenia. Po tym zabiegu usuwano z niego wewnętrzne organy i umieszczano je w słojach. Jedynym organem, którego się pozbywano był mózg (usuwany poprzez nos). Egipcjanie uważali, że jest bezużyteczny. Słoje chowano wraz z ciałem. @L@LPo usunięciu organów wewnętrznych specjaliści od balsamowania nacierali ciało olejkami i perfumami, po czym owijali je w płótno. Później ciało pokrywano natronem, rodzajem sody. Po 70 dniach ciało wypłukiwano, owijano w płótno i nacierano smołą. Smoła pomagała zabić bakterie i zapobiegała gniciu.  @L@LBalsamowanie było kosztowne, toteż stać na nie było tylko najbogatszych."
        }
    }
    message_shrine_and_temple {
        id: 162,
        
        size [30, 20]
        image { id: 12, pos [15, 15] }
        title { text: "Kaplice i świątynie", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Świątynie były uważane za rezydencje bogów. Każda z nich posiadała swych @384kapłanów opiekujących się bóstwem. Egipcjanie brali udział w kulcie poprzez składanie ofiar, lecz rzadko widywali posągi bóstw, jako że były one przechowywane wewnątrz świątyni. Wynoszono je na zewnątrz i obnoszono po mieście tylko podczas odpustów. @L@LEgipcjanie zwracali się do bogów po rady. Zadawali im pytania, na które bóstwa odpowiadały ustami kapłanów. @L@LWiększość domostw posiadała ołtarze. Często były one poświęcone bóstwu opiekującemu się domem - Bastet. W zapisach z miasta Deir el-Medina widnieje wzmianka o tym, że robotnicy nie stawili się do pracy ponieważ uczestniczyli w festiwalu na rzecz swego bóstwa. @L@LKoncept boga - patrona rozciągał się na miasta, miasteczka, wsie i regiony. Różne bóstwa czczono o różnych porach roku i w różnych okresach historii. Więcej o religii dowiesz się klikając @399tutaj."
        }
    }
    message_school_and_eduction {
        id: 163,
        
        size [30, 20]
        image { id: 34, pos [15, 15] }
        title { text: "Szkoły i oświata", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Do oświaty w starożytnym Egipcie podchodzono bardzo praktycznie. Każdy kto miał pieniądze kształcił się w określonym celu. Dla wielu kształcenie się oznaczało naukę zawodu. Niektóre dziewczęta uczyły się w zawodach tancerek, tkaczek, a w szczególności w sztuce prowadzenia domu. @L@LNajbardziej gruntowne nauki otrzymywali skrybowie. Szkoły skrybów, Per-Ankh lub 'domy życia' znajdowały się pod patronatem świątyń. Tutaj przyszli pisarze uczyli się pisma, najpierw hieratycznego, potem demotycznego, używanego w handlu. Skrybowie uczyli się kopiując manuskrypty lub gliniane tabliczki. Gdy zgłębili swój fach powierzano im papirus. Dyscyplina ta była bardzo wymagająca, a kary cielesne częste. Nauka trwała od 10 do 20 roku życia."
        }
    }
    message_library_and_literature {
        id: 164,
        
        size [30, 20]
        image {
            id: 91,
            pos [15, 15]
        }
        title {
            text: "Biblioteki i literatura",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Dzięki znajomości pisma Egipcjanie zapisali wiele wierszy, poematów i hymnów. Teksty te były przechowywane w bibliotekach związanych z Per-Ankh (Domami Życia) lub @163szkołach przy świątyniach.  @L@LEgipska literatura wyrosła z tradycji ustnej. W większości była odzwierciedleniem i zapisem opowieści. Przeważająca liczba Egipcjan była niepiśmienna, a @387skrybowie byli bajarzami, którzy zapisywali poematy na papirusie. Niektórzy bogaci mieszkańcy posiadali własne biblioteki. @L@LStarożytną literaturę egipską można podzielić na różne gatunki, m.in. na autobiografie, powieści, opowieści tradycyjne, mitologię, lamenty, poezje, hymny i inne. Najstarszą formą były towarzyszące napisom nagrobnym biografie. Popularna była też satyra."
        }
    }
    message_history_entertainment {
        id: 165,
        
        size [30, 20]
        image {
            id: 92,
            pos [15, 15]
        }
        title {
            text: "Rozrywka",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Starożytni Egipcjanie mogli wybierać spośród wielu form rozrywki. Popularne były sporty, zwłaszcza wodne, takie jak wioślarstwo i pływanie (bogaci korzystali z własnych basenów). Egipcjanie są również znani jako pierwsi niedzielni wędkarze. @L@PRównież boks był popularny. Inne sporty znane Egipcjanom to siatkówka, szczególna forma hokeja na trawie, gimnastyka, łucznictwo i podnoszenie ciężarów. @L@PWykształceni oddawali się czytaniu. Popularna była poezja, lecz nie znamy żadnych sztuk teatralnych. Dowiesz się więcej na ten temat klikając tutaj: @164biblioteki. @L@L@393Ważną częścią życia Egipcjan były festiwale."
        }
    }
    message_children {
        id: 166,
        
        size [30, 20]
        image {
            id: 93,
            pos [15, 15]
        }
        title {
            text: "Dzieci",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "W starożytnym Egipcie hołubiono dzieci i uważano je za przedłużenie życia. Na porządku dziennym były wczesne małżeństwa. Dzieci niższych klas pomagały rodzicom w polu. Dzieci z klasy średniej i wyższej spędzały czas w domu z opiekunami lub uczyły się zawodów ojców. @L@LEgipskie dzieci posiadały wiele zabawek i znały wiele gier. Grały w przeciąganie liny, pływały i łowiły ryby. @L@LDzieci i ich rodzice posiadali wiele zwierząt domowych. Były wśród nich psy, koty, ptaki i tresowane małpy, a nawet gazele i lwy."
        }
    }
    message_history_population {
        id: 167,
        
        size [30, 20]
        image {
            id: 94,
            pos [15, 15]
        }
        title {
            text: "Egipska ludność",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Starożytny Egipt pod wieloma względami przypominał współczesne społeczeństwa. Wiele osób mieszkało w centrach miejskich, gdzie było łatwo o pracę. Rzemieślnicy mieszkali w  mniejszych miasteczkach. Większość ludności zamieszkiwała położone blisko rzeki wsie. @L@LLudność Egiptu powiększała się z czasem, a jej wzrost połączony był ściśle z @154nawadnianiem. Podczas okresu przeddynastycznego ludność liczyła 350000. Pod koniec ery przedchrześcijańskiej ludność osiągnęła ponad 3 miliony."
        }
    }
    message_history_society {
        id: 168,
        
        size [30, 20]
        image { id: 5, pos [15, 15] }
        title { text: "Społeczeństwo", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Społeczeństwo egipskie podzielone było na klasy. Ludzie zazwyczaj pozostawali w tej klasie, w której się urodzili, chociaż istnieją przykłady małżeństw łączących różne klasy. @L@LNajniższą klasę stanowili rolnicy. Żyli oni najkrócej i ciężko pracowali przez cały swój żywot. Mieszkali w prostych domach, mieli proste groby i nie stać ich było na balsamowanie zwłok. @L@LKlasa średnia składała się z artystów, kupców i ludzi przemysłu. Mieszkali w dużych domach, stać ich było na balsamowanie zwłok i bogatsze groby. @L@LKlasa najbogatsza to wysocy urzędnicy. Stać ich było na luksusy. Budowali wielkie pałace, balsamowali ciała i posiadali bogate groby. Jedli też lepiej niż inni Egipcjanie, 10 do 20 cierpiało na arteriosklerozę - stwardnienie żył - spowodowane tłustą dietą, a może stresem. Przedstawiani byli jako ludzie grubi, co było oznaką ich bogactwa."
        }
    }
    message_history_juggling {
        id: 169,
        
        size [30, 20]
        image { id: 95, pos [15, 15] }
        title { text: "Żonglerzy", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Starożytni Egipcjanie byli pierwszymi żonglerami. Za czasów Średniego Państwa grób w Ben Hassana przedstawia młode kobiety pokazujące sztukę żonglerki. @L@LZnaczenie żonglerki w  starożytnym Egipcie nie jest jasne. Mogło posiadać znaczenie religijne, ale równie dobrze mogło być po prostu rozrywką."
        }
    }
    message_history_music {
        id: 170,
        
        size [30, 20]
        image {
            id: 96,
            pos [15, 15]
        }
        title {
            text: "Muzyka",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipcjanie grali na wielu instrumentach: fletach, harfach, lirach, lutniach i instrumentach perkusyjnych. Śpiewacy byli integralną częścią muzyki egipskiej, a większość skomponowanych hymnów przeznaczona była do śpiewania. @L@LInstrumentów perkusyjnych używano przy akompaniamencie i @171tańcu. Wielu tancerzy podczas występów grało na kastanietach. @L@LEgipcjanie grali również na trąbkach. Były one częścią wyposażenia wojska i są często znajdowane w grobach żołnierzy, faraonów i przywódców. Dwie trąbki znaleziono w grobowcu Tutanchamona. Jedna z nich zabrzmiała w 1939, ale po kilku dźwiękach rozpadła się w pył. Trąbka jest również kojarzona z kultem @376Ozyrysa, boga rolnictwa i Nilu. @L@LInne instrumenty również mogą mieć znaczenie religijne. Sistrum, wielki instrument wyglądający jak grzechotka, był kojarzony z Hathor, bóstwem radości, miłości i festiwali. Flety były kojarzone z bóstwem Amona, bogiem Słońca."
        }
    }
    message_history_dance {
        id: 171,
        
        size [30, 20]
        image { id: 97, pos [15, 15] }
        title { text: "Taniec", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Starożytny taniec egipski rozwinął się z rytuałów wykonywanych przez myśliwych przed łowami. Główny tancerz odpowiadał za to, by taniec był wykonany prawidłowo. @L@LPóźniej taniec stał się integralną częścią festiwali i innych uroczystości religijnych, ale był też formą rozrywki samą w sobie. Profesjonalne trupy taneczne wynajmowane były przez bogaczy. Tańcowi towarzyszyła zazwyczaj  @170muzyka. W większości tancerzami były kobiety, wiele z nich miało tatuaże Bes, bogini muzyki i tańca.  @L@LNiektórzy Egipcjanie również tańczyli, ale raczej była to rozrywka niższych klas. Mężczyźni i kobiety nigdy nie tańczyli razem. @L@LEgipski taniec przedstawiał poskramianie zwierząt. Na przykład nazywał się 'pojmanie gazeli', 'skręcony kurczak' itp."
        }
    }
    message_history_senet {
        id: 172,
        
        size [30, 20]
        image {
            id: 98,
            pos [15, 15]
        }
        title {
            text: "Senet",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Senet był najpopularniejszą grą planszową w starożytnym Egipcie. Planszę stanowiła prostokątna tablica podzielona na trzy rzędy po 10 kwadratów każdy. Grało w nią dwóch graczy, każdy posiadał po 5 pionków. Ruchy były określane przez cztery patyki rzucane przez grających. Nie zachował się zapis zasad gry, nie wiemy więc o co w niej dokładnie chodziło. Większość historyków zgadza się jednak, że gra przedstawiała podróż w życie wieczne. @L@LSenet, wraz z innymi grami był powszechny w karczmach i przy kuflu. Po ciężkim dniu pracy Egipcjanie udawali się do karczm, aby przy @194piwie i rozmowie oddawać się grze. Zarówno mężczyźni i kobiety - zwłaszcza te samotne, udawali się do pobliskich lokali."
        }
    }
    message_history_taxation_and_money {
        id: 173,
        
        size [30, 20]
        image { id: 99, pos [15, 15] }
        title { text: "Opodatkowanie", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Starożytni Egipcjanie płacili podatki Faraonowi. Ponieważ Egipcjanie nie znali pieniądza, płacono je w towarach. Na przykład rolnicy płacili pewną ilością zboża. Wysokość podatków ustalali skrybowie. @L@LWartość wyrażały debeny. Deben był metalowym dyskiem, którego wartość oceniana była po wadze."
        }
    }
    message_history_government_and_bureaucracy {
        id: 174,
        
        size [30, 20]
        image {
            id: 40,
            pos [15, 15]
        }
        title {
            text: "Rząd i biurokracja",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Rząd w starożytnym Egipcie był bardzo zbiurokratyzowany. Prawą ręką Faraona był wezyr, który nadzorował wykonywania rozkazów. Pod nim służyli nomarchowie (lokalni gubernatorzy), kanclerze, nadzorcy, merowie - lista ta jest długa. Kapłani odgrywali znaczącą rolę, jako że Egipt był państwem teokratycznym. @L@LWiele osób posiadało więcej niż jeden tytuł. Na przykład, Imhotep, który służył pod Djoserem i nadzorował budowę Piramidy schodowej, piastował urząd Wezyra, Wysokiego kapłana Patha i Nadzorcy Prac."
        }
    }
    message_history_pharaohs_home {
        id: 175,
        
        size [30, 20]
        image { id: 100, pos [15, 15] }
        title { text: "Dom Faraona", pos [125, 15] }
        subtitle { text: "Historia" }
        content {
            text: "Dom Faraona był najwytworniejszym budynkiem w mieście. Podczas gdy większość domów posiadała tylko dwa pokoje, niektóre Wille Faraona szczyciły się dziesiątkami pomieszczeń udekorowanymi z największym przepychem. @L@LTak jak @174rząd, Egipcjanie w służbie Faraona odpowiedzialni byli za wiele spraw. Faraon posiadał oficera policji, pomoc domową, manikirzystę i lokaja. @L@LPewien królewski lokaj o imieniu Nefer-Peret, miał bardzo dziwne obowiązki. Otóż odpowiadał za bezpieczeństwo czterech palestyńskich krów, dwóch krów egipskich, jednego byka i brązowy kubeł. Nic dodać nic ująć."
        }
    }
    message_history_gardens_and_public_art {
        id: 176,
        
        size [30, 20]
        image {
            id: 38,
            pos [15, 15]
        }
        title {
            text: "Ogrody i sztuka",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Wielką popularnością w starożytnym Egipcie cieszyły się ogrody i posiadała je większość domów. Oprócz @187warzyw i owoców, ogrody dostarczały miejsca odpoczynku i schronienie przed palącym słońcem. @L@LZe sztuką obcowano przede wszystkim w świątyniach. Łożono tam na nią tak wiele pieniędzy, że reszta miasta w porównaniu z nimi wyglądała bardzo mizernie."
        }
    }
    message_history_trade {
        id: 177,
        
        size [30, 20]
        image {
            id: 30,
            pos [15, 15]
        }
        title {
            text: "Handel",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "W przeciwieństwie do swoich najbliższych sąsiadów starożytny Egipt obfitował w surowce naturalne. Egipcjanie utrzymywali więc kontakty handlowe z wieloma pobliskimi krajami, takimi jak Nubia, Liban, Syria, Pont (który był prawdopodobnie brzegiem dzisiejszej Somalii), Egena. Niektóre źródła podają, iż egipscy kupcy docierali nawet na tereny dzisiejszej Turcji. @L@LNil odgrywał kluczowa rolę w egipskim handlu.  @L@LNilem transportowano również główny towar Egiptu: zboże. Jego wylewy okazały się być korzystniejsze niż deszcze w Syrii. Tak długo jak nawiedzały one Egipt, posiadał on nadwyżkę zboża. Inne towary eksportowe to płótno, papirus, soczewica, suszone ryby, złote i srebrne naczynia oraz liny. @L@LW zamian za te towary  Egipt otrzymywał inne. Najważniejsze to złoto z Nubii, drewno z Libanu, oliwa z Syrii. Egipcjanie importowali również inne luksusowe przedmioty, takie jak mirra, wino oraz bydło. Czasami Egipcjanie kupowali za granicą broń. @L@LPełne towaru karawany były łatwym łupem. Dlatego często towarzyszyły im w drodze do obcych krain oddziały wojska. Z tego powodu niektórzy historycy skłaniają się ku poglądowi, że Egipcjanie nie kupowali, ale wymuszali oddanie towarów siłą. Jednak niektóre zapisy na papirusie niepodważalnie dowodzą, że prowadzone były rozmowy handlowe. @L@LNiektóre misje handlowe były upamiętniane zapisami. Hatshepsut, kobieta na urzędzie Faraona, wysłała flotę statków do Pontu, aby kupić mirrę, kość słoniową i inne cenne towary. Wyprawa była tak udana, że upamiętniono ją poprzez zbudowanie świątyni Hatshepsut w Deir el-Bahri."
        }
    }
    message_history_ships_and_ship_making {
        id: 179,
        
        size [30, 20]
        image {
            id: 101,
            pos [15, 15]
        }
        title {
            text: "Statki i budowa okrętów",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Nil zawsze inspirował budowniczych łodzi. W okresie przeddynastycznym Egipcjanie budowali tratwy z papirusu, które odpychali od dna rzeki tyczkami. Z nastaniem okresu Piramid zaczęto budować stocznie. Statki pomagały w transporcie ciężkich materiałów potrzebnych do budowy piramid. @L@LStocznie były własnością władcy. Wyposażeni w odpowiednie narzędzia budowniczowie najpierw tworzyli kadłub okrętu klejąc deski i oplatając je linami. Po wyschnięciu lin kadłub stawał się niezwykle mocny. Gdy kadłub był gotowy, stocznie wyposażały łódź w maszt, żagle i luki na wiosła. Niektóre wielkie statki posiadały kabiny. @L@LStatki były szerokie, zaprojektowane tak, by mogły żeglować po wzburzonych falach. Nil, chociaż łatwy w żegludze, usiany był licznymi mieliznami, na które wpadali nieuważni żeglarze. @L@LStocznie budowały statki różnych rozmiarów. Okręty służyły do transportowania materiałów używanych przy budowie świątyni Hatshepsut, która miała 82 metry długości. Jednym z najciekawszych odkryć archeologicznych była barka Khufu. Znaleziona w 1224 kawałkach na północnej stronie piramidy Khufu została zrekonstruowana w 1960 roku. Łódź ma ponad 43 metry długości i 6 metrów szerokości, miejsca dla 10 wioślarzy plus dwa dodatkowe miejsca dla sterników. Niektórzy spekulują, że to symboliczny okręt Słońca. Inni uważają, że była to barka transportująca szczątki Khufu do jego piramidy lub łódź, której używał za życia."
        }
    }
    message_history_enemies {
        id: 181,
        
        size [30, 20]
        image {
            id: 102,
            pos [15, 15]
        }
        title {
            text: "Wrogowie",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipt utrzymywał ożywione kontakty z sąsiadami, ale nie zawsze miały one przyjazny charakter. Egipt wielokrotnie ulegał najazdom. Przez lata obcy rządzili krajem i mianowali się Faraonami. Aż do inwazji perskiej Egipcjanie odbijali swe ziemie. Egipt również nie pozostawał dłużny sąsiadom. W czasach Nowego Państwa prowadził ekspansyjną politykę i napadał na ościenne kraje. @L@LWśród najechanych przez Egipt krain była Nubia i Kusz. Nubia została zaatakowana dość wcześnie (około 2900 p.n.e.), gdyż Egiptowi zależało na uzyskaniu dostępu do złota i innych kruszców. W późniejszym okresie Nubia odpowiedziała atakiem, a jej władcy zaczęli rządzić Egiptem. @L@LNad Zatoką Synajską Egipt walczył z Kananejczykami, Filistynami, Beduinami (dzisiejsza Syria) i Hetytami. W czasie drugiego Okresu Średniego Egiptem rządzili zdobywcy z miasta Hyksos. Szanowali oni egipskie tradycje, ale jednocześnie wprowadzili wiele innowacji, takich jak rydwan. Hyksos rządził Egiptem przez 100 lat, dopóki nie został pokonany przez Ahmose I, który odzyskał władzę. @L@LNa zachodzie Egipt zaangażował się w wojny z licznymi plemionami libijskimi, zwłaszcza z Tehenu i Temehu.  Tehen i Temeh próbowały zdobyć egipską deltę, ale zostały zatrzymane przez Ustawhosa I. W utrzymywaniu najeźdźców z dala od państwa faraonów pomagały @182forty. @L@LW końcu potężne Imperium Rzymskie osiągnęło wybrzeże Egiptu za panowania Ptolemeuszy. Potęga militarna Egiptu malała, jednak skarbce i spichlerze były ciągle zasobne i przyciągnęły zazdrosne oczy Juliusza Cezara i jego następców. Przybycie legionów na egipskie ziemie, wyznaczyły początek końca długiej historii egipskiej dominacji w basenie Morza Śródziemnego. @L@LKliknij @184tutaj, aby dowiedzieć się więcej o egipskim wojsku."
        }
    }
    message_history_defensive_structures {
        id: 182,
        
        size [30, 20]
        image {
            id: 103,
            pos [15, 15]
        }
        title {
            text: "Struktury obronne",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipt chronił swe miasta za pomocą wież. Wykonywano je z cegieł, na podstawie walca lub kwadratu. Wykopaliska w Abu (Elefantyna) w południowym Egipcie blisko granicy z Nubią, odkryły grube, kręte wieże. @L@LEgipt bronił swych granic siecią fortec. 13 z nich stanęło na wschodnim brzegu Nilu."
        }
    }
    message_history_law {
        id: 183,
        
        size [30, 20]
        image {
            id: 104,
            pos [15, 15]
        }
        title {
            text: "Prawo",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Szukający sprawiedliwości Egipcjanie zwracali się do sędziego. W zależności od wnoszonej sprawy decydował o niej sędzia lub wezyr. @L@LWszyscy odpowiadali przed prawem bez względu na status społeczny. W pewnej scenie wyrytej na kaplicy mastaby wezyr, lokalny rządca został oskarżony o sprzeniewierzenie pieniędzy z podatków. Także kobiety aktywnie brały udział w sprawach sądowych. Na przykład pewna kobieta została złapana na gorącym uczynku podczas kradzieży narzędzi i naczynia z ołtarza Amuna. @L@LKary za zbrodnie były surowe: skazywano albo na chłostę, albo na przymusowe prace. W czasie Nowego Państwa kara za kradzież wynosiła 100 biczów i pięć otwartych ran. Niektóre, zwłaszcza te najohydniejsze zbrodnie karane były obcięciem nosa i wygnaniem. @L@LPrawo Egipskie nie było skodyfikowane i większość kar wymierzano według uznania sędziego. @L@LZasadami sprawiedliwości kierowano się również w życiu po śmierci. Wszystkich zmarłych przed wejściem do drugiego świata czekała groźna próba. Było to ważenie dobrych i złych uczynków. Jeśli dobre uczynki przeważały nad złymi zmarły doznawał szczęścia życia wiecznego. Jeśli było odwrotnie, oddawano go na pastwę suce Ammit i nie mógł on wejść do pośmiertnej krainy."
        }
    }
    message_history_military {
        id: 184,
        
        size [30, 20]
        image {
            id: 105,
            pos [15, 15]
        }
        title {
            text: "Wojsko",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Armia egipska ewoluowała przez tysiące lat. Za czasów Starego Państwa wojsko było zwoływane jedynie w razie potrzeby i zazwyczaj składało się z możnych lub najemników. Stare Państwo nie posiadało armii zawodowej. Żołnierze powracali do swych dawnych zajęć, gdy nie byli już dłużej potrzebni. Armia składała się z dwóch formacji: piechoty i żołnierzy na rydwanach. Piechota dzieliła się na: żołnierzy do walki wręcz i walczących na odległość. Rydwany były używane w atakach na zwarte linie obrony wroga. Uzbrojeni w łuki i strzały żołnierze wbijali się rozpędzonym rydwanem w wojska nieprzyjaciela. Często dochodziło do walk okrętów, chociaż flota nie stanowiła oddzielnych sił armii, a jedynie była częścią sił lądowych. Cudzoziemcy stanowili znaczną część wojska egipskiego. Nubijczycy, Libijczycy, Azjaci - wszyscy walczyli w szeregach armii Egiptu. @L@LArmia egipska w czasach Starego Państwa zorganizowana była w bataliony. W Nowym Państwie bataliony podzielono na dywizje, które nazywano ku czci bogów. Skrybowie i administratorzy szli z wojskiem, aby spisywać wydarzenia. @L@LKliknij @196tutaj, a dowiesz się o uzbrojeniu armii egipskiej."
        }
    }
    message_history_grain_and_barley {
        id: 185,
        
        size [30, 20]
        image {
            id: 106,
            pos [15, 15]
        }
        title {
            text: "Zboże i jęczmień",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Uprawa zbóż (zarówno pszenicy, jak i jęczmienia) dostarczała surowca na najbardziej podstawowy pokarm starożytnego Egiptu: chleb. Pszenicę i jęczmień mielono na mąkę, z której pieczono chleb. Więcej o wykorzystaniu chleba z jęczmienia przeczytasz w haśle @194Piwo. @L@LEgipcjanie uprawiali trzy rodzaje pszenicy: płaskurkę, samopszę i orkisz. Pszenicę przerabiano na mąkę, zaczynając od młócki. Kłosy rozkładano na ziemi i wpuszczano na nie bydło lub inne duże zwierzęta, by je deptały. Takie ubijanie uwalniało ziarno ze snopów. Następnie oddzielano je od plew i innych zanieczyszczeń przez przesiewanie albo podrzucanie w powietrze. Wiatr unosił lżejsze plewy, a cięższe ziarno opadało na ziemię. Oczyszczone zboże zabierano do @5spichlerzy. Tam mielono je na mąkę i przechowywano na przyszłość.  @L@LAby upiec chleb, z mąki wyrabiano ciasto i wlewano je do glinianych form różnych kształtów. Najpopularniejszy był stożek. Ciasto pieczono w palenisku otoczonym rozżarzonymi węglami i popiołem. Chleb wypiekano zarówno w domach, jak i w piekarniach, gdzie zajmowali się tym zawodowi piekarze. Archeolodzy przypuszczają, że z powodu unoszącego się popiołu zawodowi piekarze mogli nie cieszyć się najlepszym zdrowiem."
        }
    }
    message_history_cattle_ranching_and_fishing {
        id: 186,
        
        size [30, 20]
        image {
            id: 13,
            pos [15, 15]
        }
        title {
            text: "Hodowla bydła i rybołówstwo",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipcjanie hodowali w gospodarstwach różne zwierzęta na pokarm. Najpospolitsze było długorogie bydło. Doglądali go pasterze, których w scenach grobowych przedstawiano zwykle jako bardzo chudych i nieogolonych. Bydło wypędzano na pastwiska. Czasem posyłano je na świeżo zżęte pola, by zjadało słomę i plewy. @L@LEgipcjanie hodowali też owce, kozy i świnie, a także gęsi i inne ptactwo. Trzymali również konie – nie na mięso, lecz do zaprzęgów rydwanów najznamienitszych Egipcjan. Konia sprowadzili do Egiptu Hyksosi, jedni z @181najeźdźców Egiptu. @L@LInnym źródłem pożywienia były ryby, choć wydaje się, że jadały je głównie niższe warstwy. Egipcjanie łowili je na kilka sposobów. Niektórzy wypływali czółnami i łowili po jednej rybie na wędkę z linką i haczykiem. Budowano też pułapki, by chwytać ich więcej. Najskuteczniejszy był jednak niewód. Połów bywał tak obfity, że do wyciągnięcia sieci potrzeba było dwóch łodzi z załogami. @L@LZawód rybaka wiązał się z niebezpieczeństwami. Pewien gatunek suma miał jadowity kolec w płetwie grzbietowej, a do tego zawsze groziły krokodyle. W łodziach rybacy byli w miarę bezpieczni, ale gdy łódź się wywróciła, krokodyl zwykle był już tuż obok."
        }
    }
    message_history_fruits_and_vegetables {
        id: 187,
        
        size [30, 20]
        image {
            id: 107,
            pos [15, 15]
        }
        title {
            text: "Owoce i warzywa",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "@185Zboże i jęczmień były głównym źródłem pożywienia starożytnych Egipcjan, lecz hodowali oni również wiele odmian warzyw i owoców. Fasola, soczewica, zielony groch, ogórki i czosnek znajdowały wielu amatorów. Wśród owoców najpopularniejsze były figi, daktyle, winogrona i owoce granatu. Egipcjanie używali wielu przypraw, a wśród nich cynamonu, kminku i kolendry."
        }
    }
    message_history_reeds {
        id: 188,
        
        size [30, 20]
        image {
            id: 108,
            pos [15, 15]
        }
        title {
            text: "Trzcina",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Osiągająca do 8 metrów wysokości trzcina papirusu była używana do wyrabiania papieru. Nadawała się też do wyrabiania mat, lin i sandałów. Miąższ trzciny był jadalny. Twarde łodygi mogły zastępować drewno, a liście rośliny nadawały się do plecenia tratw. Papirus został niemal w całości wytrzebiony, lecz ostatnio przeżywa swój wielki powrót."
        }
    }
    message_history_flax {
        id: 189,
        
        size [30, 20]
        image {
            id: 109,
            pos [15, 15]
        }
        title {
            text: "Len",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Z lnu wytwarzano @398płótno, główny materiał starożytnego Egiptu. Ponieważ łodygi stanowiły najcenniejszą część rośliny, musiała ona zostać wyrwana, a nie ścięta. Po zebraniu odcinano korzenie i czubki, a następnie suszono łodygi na słońcu. Moczono je potem w wodzie przez dwa tygodnie, po czym rozgniatano kamieniami na miazgę, tak by oddzielić włókna. Te wysyłano do tkaczek, które robiły z nich płótno."
        }
    }
    message_history_clay {
        id: 190,
        
        size [30, 20]
        image {
            id: 110,
            pos [15, 15]
        }
        title {
            text: "Glina",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Glina była łatwo dostępna w starożytnym Egipcie. Jej jakość różniła się w zależności od regionu skąd pochodziła. Wylewy nanosiły osady gliny, które należało potem wydobyć i ulepić z nich garnki. W regionach pustynnych znajdowano jej osady w piaskowcu. Ten rodzaj nadawał się do wyrobu innych wyrobów garncarskich i miał lekko różowy odcień. Wyroby garncarskie z gliny z Nilu były często czarne lub czerwone. Sprawdź @198wyroby&garncarskie."
        }
    }
    message_history_gold_and_gold_mining {
        id: 191,
        
        size [30, 20]
        image {
            id: 22,
            pos [15, 15]
        }
        title {
            text: "Złoto i kopalnie złota",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Złoto znajdowano przede wszystkim na pustyni we wschodnim Egipcie i Nubii. Wydobycie złota było pracochłonne. Na pustyni żyły złota ukryte były w pokładach granitu. Granit mielono na pył, zanurzano w wodzie i oddzielano od złota. Był to bardzo czasochłonny proces. Złoża były jednak obfite i warte straconego czasu. @L@LWydobyte złoto przetapiano, aby przygotować je do obróbki. Gdy wystygło po zanurzeniu w wodzie, formowały się z niego bryłki, które dostarczano złotnikom. @L@LSkrybowie prowadzili ścisły spis złota. Zważone bryłki przewożono pod nadzorem, a potem wyrabiano z nich przedmioty, również pod ciągłą obserwacją skrybów. @L@LMimo że w Egipcie było sporo tego cennego kruszcu, większość przedmiotów nie była wykonywana ze szczerego złota, lecz jedynie pozłacana."
        }
    }
    message_history_wood_and_its_uses {
        id: 192,
        
        size [30, 20]
        image {
            id: 111,
            pos [15, 15]
        }
        title {
            text: "Drewno i jego użycie",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipt nie obfitował w lasy. Ziemia była wprawdzie dość żyzna, by rosły na niej drzewa, jednak wylewy wyrywały je z korzeniami. @L@LPonieważ drzewa miały być miejscem mieszkania bogów, drwale musieli otrzymać specjalne zezwolenie na ich wycinkę. Drewno Egipskie było kruche, większość tego surowca musiała być więc importowana z Libanu, Syrii i Izraela. Gdy Egipt w końcu podbił te ziemie za czasów Nowego Państwa, wycinano ich tak wiele, że niemal wytrzebiono całkowicie. @L@LDrewno było używane w budownictwie, a także do wyrobu mebli i trumien."
        }
    }
    message_history_quarries {
        id: 193,
        
        size [30, 20]
        image {
            id: 112,
            pos [15, 15]
        }
        title {
            text: "Kopalnie",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipcjanie wydobywali różne rodzaje kamienia potrzebnego do budowy piramid. Głównie piaskowiec, granit, wapień, bazalt, alabaster i porfyr. Kamieniarze byli wyposażeni w siekiery, dłuta i miedziane piły. @L@LWiększość kamieniołomów funkcjonowała tylko podczas wylewów, gdy budowy potrzebowały najwięcej materiału. Niektóre działały przez cały rok, zwłaszcza jeśli prowadzono budowę piramidy. @L@LBloki transportowano na miejsce ich przeznaczenia umieszczając je na saniach ciągniętych przez robotników. Pod płozy sań często podkładano drewniane pale, co ułatwiało pracę. Niekiedy lano przed sanie wodę, aby ułatwić ich jazdę. @L@LNiektóre prace w kamieniołomach wykonywali niewolnicy, chociaż Egipcjanie stanowili większość siły roboczej."
        }
    }
    message_history_beer {
        id: 194,
        
        size [30, 20]
        image {
            id: 113,
            pos [15, 15]
        }
        title {
            text: "Piwo",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Piwo było ulubionym napojem starożytnych Egipcjan. Trwają gorące spory o szczegóły egipskiego piwowarstwa. Jak warzono piwo?  Czy doprawiano je owocami?  Czy robiono je z jęczmienia, czy z innego zboża?  A co ze słodowaniem?  Trwają badania, które mają odpowiedzieć na te wszystkie pytania. @L@LZ malowideł na ścianach grobowców wynika, że jedna z egipskich metod polegała na upieczeniu specjalnego bochenka chleba. Kruszono go i umieszczano na sicie. Potem przelewano przez nie wodę, a powstałą miksturę zlewano do naczyń i poddawano fermentacji. Warzeniem piwa zajmowały się głównie kobiety, a w papirusach zidentyfikowano około 17 jego rodzajów. @L@LEgipcjanie pili piwo ze specjalnych kubków. Miały zagiętą rurkę, trochę jak słomkę. Na jej końcu znajdował się filtr, który zatrzymywał stałe resztki mogące pływać w piwie. Piwo pito nie tylko w domu, lecz także w tawernach i gospodach. Więcej o tym, co działo się w tych sąsiedzkich szynkach, przeczytasz, klikając @172tutaj."
        }
    }
    message_history_papyrus_making {
        id: 195,
        
        size [30, 20]
        image {
            id: 48,
            pos [15, 15]
        }
        title {
            text: "Wyrób papirusu",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Wyrób papirusu był procesem skomplikowanym. Najpierw ściągano skórkę z trzciny papirusu tak, by odkryć miąższ. Ten z kolei układano obok siebie na kawałku materiału, tak by jego warstwy nachodziły na siebie. Gdy otrzymano pożądaną szerokość nakładano kolejne warstwy miąższu, tym razem na skos. Ubijano go młotkami z drewna do otrzymania jednego płatu. Suszono go na słońcu i często polerowano kamieniem."
        }
    }
    message_history_weapons {
        id: 196,
        
        size [30, 20]
        image {
            id: 114,
            pos [15, 15]
        }
        title {
            text: "Broń",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Starożytni Egipcjanie używali wielu rodzajów broni. Żołnierze walczący wręcz używali maczug, sztyletów i toporów. Głównym orężem żołnierzy walczących na odległość były łuki i strzały oraz proce. Uzbrojenie zmieniło się znacznie podczas panowania Hyksos. Wprowadzono wówczas konie i rydwany."
        }
    }
    message_history_luxury_goods {
        id: 197,
        
        size [30, 20]
        image {
            id: 115,
            pos [15, 15]
        }
        title {
            text: "Dobra luksusowe",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Żywność, woda i ubranie zadowalały ubogich. Wyższym klasom w starożytnym Egipcie potrzebne były przedmioty zbytku, aby mogły kultywować swój wystawny styl życia. Jednym z takich przedmiotów były kosmetyki. Malowali się zarówno mężczyźni, jak i kobiety. Egipcjanie wierzyli, że malowanie oczu chroni twarz. Kobiety używały również henny do włosów i paznokci. @L@LEgipcjanie przywiązywali dużą wagę do higieny ciała. Często oddawali się kąpielom i namaszczali ciało olejkami. @L@LWielu Egipcjan nosiło peruki. Włosy ścinali bowiem na krótko, aby nie mieć wszy. @L@LKolejnym symbolem bogactwa była @382biżuteria."
        }
    }
    message_history_pottery {
        id: 198,
        
        size [30, 20]
        image {
            id: 25,
            pos [15, 15]
        }
        title {
            text: "Wyroby garncarskie",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Mało który dom obywał się bez zapasu glinianych naczyń. Garncarstwo, jedno z najstarszych rzemiosł starożytnego Egiptu, narodziło się w domu, gdzie kobiety lepiły wszelkie naczynia potrzebne do gotowania. Tak jak inne rzemiosła w Egipcie, przeniosło się z domowego zacisza do warsztatu. @L@LPierwszym etapem wyrobu naczyń było przygotowanie @190gliny. Trzeba ją było wyrobić, a często dodawano do niej słomę lub plewy jako spoiwo. Mężczyźni ugniatali glinę rękami lub deptali ją stopami, aż stawała się plastyczna. Potem umieszczano ją na kole, by nadać jej kształt. @L@LKoło garncarskie zmieniało się z upływem czasu. W najwcześniejszej postaci garncarz jedną ręką obracał koło, a drugą formował glinę. Ponieważ nie mógł obracać go zbyt szybko, naczynia trzeba było później wygładzać ręcznie. W czasach Nowego Państwa druga osoba kręciła kołem obiema rękami, a garncarz kształtował naczynie. Dzięki temu gotowy wyrób był znacznie gładszy. Pod koniec Nowego Państwa garncarz znów sam obracał koło, tym razem stopami, co dawało najgładsze jak dotąd naczynia. @L@LUformowane naczynia zostawiano do wyschnięcia. W czasie suszenia je zdobiono. Po wysuszeniu wypalano je w piecu. Był to duży piec z komorą ogniową u podstawy, oddzieloną od górnej komory glinianym rusztem. Na nim ustawiano naczynia. Górną komorę zamykano, zostawiając tylko otwór na dym. Po wypaleniu wyrób był gotowy i przechowywano go, aż był potrzebny."
        }
    }
    message_history_bazaar {
        id: 199,
        
        size [30, 20]
        image {
            id: 116,
            pos [15, 15]
        }
        title {
            text: "Bazary",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Bazary były głośne i tłoczne. Sprzedawcy, zarówno mężczyźni i kobiety, wystawiali swoje towary, a kupcy targowali się z nimi o niższe ceny. Bazary zazwyczaj znajdowały się blisko Nilu, aby łatwo można było transportować towary łodziami. @L@LBazary były częstym motywem płaskorzeźb w grobowcach. Na grobowcu Khnumhotepa i Ninakhkhnuma, manikiurzystów Faraona, widnieją pełne wrzawy sceny z bazarów"
        }
    }
    message_history_nubt {
        id: 200,
        type: 3,
        size [40, 30]
        title {
            text: "Nubt",

        }
        subtitle {
            text: "Narodziny wsi",

        }
        content {
            text: "@PWitaj w Egipcie, ziemi Faraona! Weźmiesz tutaj udział w historii jednej z najstarszych cywilizacji świata, obejmującej ponad piętnaście wieków i dziesiątki generacji. Musisz utrzymywać rodzinę, rozwijać ją z pokolenia na pokolenie od zarania najstarszego państwa, aż do najwspanialszych jego osiągnięć.     @PNasza historia zaczyna się ponad pięć tysięcy lat temu u brzegów Nilu, w krainie zwanej Nubt. Tutaj ludzie starają się przetrwać w palącym słońcu i ostrym klimacie. Bądź ich przywódcą, daj im schronienie.."
        }
    }
    message_history_thinis_2 {
        id: 201,
        type: 3,
        size [40, 30]
        title {
            text: "Thinis",

        }
        subtitle {
            text: "Świt cywilizacji",

        }
        content {
            text: "@PPo wielu latach Twoja rodzina osiedliła się w dolinie Thinis, w Górnym Egipcie. Stąd właśnie grupa kacyków stara się rozciągnąć swą władzę na pozostałe ziemie i zjednoczyć je pod swym przywództwem.   @PZałożenie Thinis i stworzenie z niego wielkiego miasta sprawi, że plany te powiodą się i Thinis zdobędzie panowanie nad Dolnym Egiptem i ziemiami wzdłuż Nilu. Miasto zapewni ludności rozrywkę, świątynie i poczucie bezpieczeństwa."
        }
    }
    message_history_perwadjyt {
        id: 202,
        type: 3,
        size [40, 30]
        title {
            text: "Perwadjyt",

        }
        subtitle {
            text: "Niebezpieczny Nil",

        }
        content {
            text: "@PArystokracja Thinis będzie chciała zjednoczyć ziemie wzdłuż Nilu pod jednym panującym. Aby w tym pomóc, założysz silną społeczność w Perwadjyt, w wilgotnej delcie Nilu Dolnego Egiptu. Musisz rozciągnąć swoje wpływy na to całe terytorium. Aby ludzie mieli co jeść musisz nauczyć się sztuki uprawy roli. @LEgipski rolnik rozpoczął zagospodarowywanie bogatych i żyznych ziem wzdłuż Nilu siejąc na nich zboże. Nil może okazać się jednak zdradliwy. Roi się od krokodyli, wywołuje malarię, a gdy wylewa z brzegów, niszczy wszystko po drodze."
        }
    }
    message_history_nekhen {
        id: 203,
        type: 3,
        size [40, 30]
        title {
            text: "Nekhen",

        }
        subtitle {
            text: "Pierwszy Faraon",

        }
        content {
            text: "Podczas gdy ludzie mieszkający wzdłuż doliny Nilu walczą o przetrwanie w trudnym klimacie, do władzy doszedł miejscowy król Anrmer. Chociaż Anrmer zdominował większość ziem, nie zjednoczył ich jednak na dobre pod swoim berłem. Anrmer chce ustanowić Ciebie swoim gubernatorem w mieście Nekhen. To miasto wzniesie wiele świątyń ku czci bóstw Egiptu i będzie posiadało wiele miejsc rozrywki."
        }
    }
    message_history_men_nefer {
        id: 204,
        type: 3,
        size [40, 30]
        title {
            text: "Men-nefer",

        }
        subtitle {
            text: "Założenie stolicy",

        }
        content {
            text: "Po długiej walce o zjednoczenie, Król Hor-Aha zdołał połączyć oba królestwa Górnego i Dolnego Egiptu i mianował się Faraonem wszystkich Egipcjan! Jako symbol swej suwerenności ustanowił stolicę Egiptu w Men-nefer, z której będzie rządził całym krajem. Ponieważ Twoja rodzina od wielu pokoleń służy tej ziemi, Faraon wybrał Cię na architekta miasta. W związku z tym, że stolica jest symbolem Królestwa, jej mieszkańcom należy się coś więcej. Możesz dać im wykształcenie, budować piękne domy i grobowce dla możnych miasta."
        }
    }
    message_history_timna {
        id: 205,
        type: 3,
        size [40, 30]
        title {
            text: "Timna",

        }
        subtitle {
            text: "Ekspedycja do Siani",

        }
        content {
            text: "Nowy Faraon, Den, objął tron Egipski. Wrogowie zbliżają się do granic państwa, a brakuje miedzi do wyrobu broni na wyposażenie wojska. Faraon rozkazał wysłać ekspedycję do ziem Siani, położonych poza naszymi granicami na obszarach zamieszkałych przez Beduinów. Ziemia zwana Timna jest bogata w złoto i miedź, jak również w turkus i inne kamienie szlachetne. Warunki będą ciężkie, klimat ostry. Potrzebujesz żywności, wody i płótna. Faraon będzie żądał częstych dostaw z Siani. Możesz użyć nadwyżki tych przedmiotów, aby wesprzeć ekspedycję. Miej się na baczności, bo Beduini to świetni wojownicy i nie pozwolą Ci bezkarnie najechać ich ziem i rabować bogactw. @PAby ulżyć sobie w tych ciężkich warunkach, ludzie budują pawilony na skrzyżowaniach dróg. Mieszkańcy mogą relaksować się w nich słuchając muzyki i oglądając występy artystów. Możesz budować również szkoły tańca, gdyż dostarczają one ulubionej rozrywki."
        }
    }
    message_history_behdet {
        id: 206,
        type: 3,
        size [40, 30]
        title {
            text: "Behdet",

        }
        subtitle {
            text: "Flota Faraona",

        }
        content {
            text: "Egipskie wojsko nie ma sobie równych w całym świecie, ale nowy Faraon - Khasekhemwy domaga się również potężnej floty w Behdet. Wielka flota konieczna jest do zdominowania mórz. Niestety w kraju brakuje dobrego drzewa, więc należy za wielkie pieniądze sprowadzić cedr z Libanu, ziemi na północnym wschodzie. Na szczęście eksport papirusu zapewni na ten cel dość pieniędzy."
        }
    }
    message_history_abedju {
        id: 207,
        type: 3,
        size [40, 30]
        title {
            text: "Abjedu",

        }
        subtitle {
            text: "Podbój mórz",

        }
        content {
            text: "Abjedu, miejsce spoczynku naszych przodków powiększyło się do rozmiarów wielkiej nekropolii. Większość szlachetnych mężczyzn i kobiet chce spocząć właśnie tam. Aby złożyć im cześć, Faraon Khasekhemwy rozkazał budowę trzech wielkich grobowców.  @L@LFaraon zarządził również budowę floty w Behdet, chcąc zapewnić naszym granicom bezpieczeństwo. Niestety w kraju brakuje dobrego drzewa, więc należy za wielkie pieniądze sprowadzać cedr z Libanu, ziemi na północnym wschodzie. Na szczęście eksport papirusu zapewni dość pieniędzy na ten cel."
        }
    }
    message_history_selima {
        id: 208,
        type: 3,
        size [40, 30]
        title {
            text: "Selima",

        }
        subtitle {
            text: "Droga do Afryki",

        }
        content {
            text: "@PNowy Faraon, Nebka, ogłosił początek trzeciej dynastii. Nebka wprowadził nową administrację i podzielił kraj na dystrykty, mające pozostać pod zwierzchnictwem lokalnego władcy 'Nomarchy'. Chociaż system ten może wydawać się nieefektywny, za jego panowania dokonano wielkiego przełomu w sztuce i architekturze. @L@PKarawany kupców zaczęły dostarczać krajowi wiele egotycznych towarów. W celu zabezpieczenia szlaków handlowych, Faraon Nebka chce, byś założył batalion obok odległej od granic państwa oazy Selima, mającej kluczowe znaczenie w handlu.   @L@PZnajdziesz tam drzewa nadające się do wycięcia, po sprzedaży których uzyskasz środki na powołanie batalionu. Aby wykuć broń, możesz pozyskać miedź z nowo otwartej kopalni w Timna, w ziemi Siani. @L@PZ oazy Selima możesz importować heban z Afryki. Gdy uda Ci się zorganizować batalion, będziesz mógł dostarczać heban wszystkim krainom królestwa."
        }
    }
    message_history_abu {
        id: 209,
        type: 3,
        size [40, 30]
        title {
            text: "Abu",

        }
        subtitle {
            text: "Granica Nubiny",

        }
        content {
            text: "@PNowy Faraon, Nebka, ogłosił początek panowania trzeciej dynastii. Nebka wprowadził nową administrację, podzielił kraj na dystrykty, mające pozostać pod zwierzchnictwem lokalnego władcy 'Nomarchy'. Chociaż system ten może wydawać się nieefektywny, za jego panowania dokonano wielkiego przełomu w sztuce i architekturze.  @PFaraon chce rozciągnąć swoją władzę na znajdującą się na południe od Egiptu Nubię. Rozkazał założenie miasta na pierwszej katarakcie Nilu, na ziemiach Abu, gdzie znajdują się wielkie złoża kamieni szlachetnych, granitu i piaskowca.   @PRozwijająca się Nekropolia Abjedu potrzebuje coraz więcej tych materiałów. Stolica Men-nefer potrzebuje cegły do budowy grobowców, więc Faraon może zażądać wysłania ładunku tego materiału. @PFaraon Nebka rozkazał aby jeden z Twych ludzi założył batalion w odległej od granic państwa oazie Selima, mającej kluczowe znaczenie dla handlu. Kiedy zostanie to zrobione, będziesz mógł importować z Selimy heban, bardzo drogi towar luksusowy."
        }
    }
    message_history_saqqara {
        id: 210,
        type: 3,
        size [40, 30]
        title {
            text: "Saqqara",

        }
        subtitle {
            text: "Pierwsza Piramida",

        }
        content {
            text: "Dojście do tronu Faraona Djosera zapoczątkowało nową erę myśli, nauki i sztuki. W miejscowości Saqqara powstaje cmentarz królewski, w którym pochowani zostaną tacy arystokraci, jak Hezyre i Khabausokar, zausznicy Faraona.   @PW miejscu tym miała powstać budowla, jakiej jeszcze świat nie widział. Nie mała, jak mastaby, lecz wielka, złożona z nakładających się na siebie bloków kamienia, tak by nie zniszczył jej upływ czasu. Pnąc się ku górze miała również chwalić imię Faraona. Zaprojektował ją Imhotep. W głębi, w sarkofagu miało spocząć na wieczność ciało władcy. @PKapłani w nekropolii Abjedu dopracowali do finezji sztukę balsamowania zwłok, co otwierało zmarłemu drzwi do wiecznego spokoju. @PNasz batalion w oazie Selima wciąż się rozwija, dzięki czemu z Afryki zaczęliśmy importować heban.  @PFaraon ofiarował Ci na ten cel pieniądze. Nie zawiedź go."
        }
    }
    message_history_serabit_khadim {
        id: 211,
        type: 3,
        size [40, 30]
        title {
            text: "Serabit Khadim",

        }
        subtitle {
            text: "Beduini ze wschodu",

        }
        content {
            text: "Tak jak przed nim Den, Faraon Huni rozkazał przeprowadzenie ekspedycji do ziemi Siani, aby pozyskać kamienie szlachetne i miedź. Chce byś to Ty poprowadził tę wyprawę do miejsca zwanego Serabit Khadim, gdzie znajdują się pozostałości wczesnych egipskich osiedli. Nie wiadomo w jakim są teraz stanie, lecz mogą wciąż być pomocne w wyprawie.  @PBądź świadom, że ostatnia ekspedycja nie powróciła. Późniejsza, która miała ją odnaleźć też przepadła bez wieści. Tym niemniej, jeśli mamy uzbroić nasze wojska, potrzebna jest miedź, której brakuje w Egipcie. @PPrzygotuj się, bo możesz być wciąż atakowany przez wroga -  Beduinów z pustyni Siani lub ze strony Kananejczyków."
        }
    }
    message_history_meidum {
        id: 212,
        type: 3,
        size [40, 30]
        title {
            text: "Meidum",

        }
        subtitle {
            text: "Królewska Nekropolia",

        }
        content {
            text: "Faraon Huni chciałby podobnie jak przed nim Djoser spędzić wieczność w piramidzie. Chce być otoczony grobami ludzi szlachetnych i dlatego wybrał Meidum w Dolnym Egipcie jako miejsce na cmentarz.   @PNa znak wdzięczności za Twe usługi dla faraonów pozwolił i Tobie spocząć we własnym grobowcu wraz z najszlachetniejszymi Egipcjanami w Meidum. Jest to wielki zaszczyt dla Twojej rodziny. @PPragnąc zapewnić kontynuację tradycji literackich, Faraon każe zbudować bibliotekę królewską. Zapisane zwoje papirusu dotrą do wyższych klas i pomogą podnieść poziom oświaty.  @PFaraon wysłał jednego ze swych najbliższych zauszników z ekspedycją do Serabit Khadim, na nieprzyjazne ziemie Siani, aby pozyskać kamienie szlachetne i turkus. Jeśli ekspedycja się powiedzie będziesz mógł sprowadzać kamienie szlachetne. Jubilerzy mogą ich używać do wyrobu wielu przedmiotów zbytku. @PWciąż rozwijające się miasto Behdet przestało eksportować wiele z towarów, które można było znaleźć tylko tam."
        }
    }
    message_history_buhen {
        id: 213,
        type: 3,
        size [40, 30]
        title {
            text: "Buhen",

        }
        subtitle {
            text: "Ekspansja na tereny Nubii",

        }
        content {
            text: "Jednym z najznamienitszych faraonów rządzących Egiptem był Snofru. Dążył on do poszerzenia terytorium państwa o sąsiednie ziemie położone na południu. Kazał zaatakować Nubię i ustanowić fort w mieście Buhen obok drugiej katarakty Nilu. Tam też musisz wznieść granitowy obelisk, który zaznaczy nowe granice. @PW Buhen napotkasz na ostry opór ze strony nubijskich wojowników. Pomimo tego, że walczą oni na śmierć i życie, masz szansę pokonać wroga, gdyż Twoi żołnierze pochodzą z najlepszych akademii. Co więcej, Twe wojska potrafią budować świetne struktury obronne. Wieże i bramy wjazdowe okażą się kluczem do zwycięstwa. Jeśli zajdzie taka potrzeba, statki pomogą Ci w transporcie wojska.  @PNa północy nawiązaliśmy kontakty z Enkomi, ludem z Cypru. Ich ziemie obfitują w miedź, którą chcemy zakupić. Jednak dzięki niedawno założonym egipskim kopalniom w Serabit Khadim na ziemiach Siani, możemy zaopatrzyć nasz kraj w miedź dużo taniej.  Dostawy z Serabit Khadim są nieregularne z powodu ciągłych ataków ze strony Beduinów i Kanenejczyków i nie jesteśmy pewni, czy nasze wojska tam się utrzymają. @PMiejsce pochówku Faraona jest konstruowane obecnie w Dahshur. Powinieneś czasami wysłać tam transport piaskowca, aby wesprzeć ten wielki projekt."
        }
    }
    message_history_south_dahshur {
        id: 214,
        type: 3,
        size [40, 30]
        title {
            text: "Południowy Dahshur",

        }
        subtitle {
            text: "Snofru, Zgięta Piramida",

        }
        content {
            text: "@PJednym z najznamienitszych faraonów rządzących Egiptem był Snofru. Jego architekci skonstruowali piramidę jeszcze bardziej wymyślną, niż piramida Huni. Faraon chce obejrzeć plac budowy. Będziesz musiał założyć sporą osadę na południe od Dahshur, gdzie ma stanąć Zgięta Piramida. Miasto będzie mogło wtedy dostarczyć dość siły roboczej na budowę. @PZgięta Piramida ma posiadać kamienny trzon, a z wierzchu ma być wyłożona świecącym w pustynnym słońcu piaskowcem. Wystarczającą ilość piaskowca znajdziesz w Dahshur, ale musisz sprowadzić więcej kamienia. @PFaraon chce przesunąć nasze granice dalej na południe i w tym celu wysłał wojska do Nubii, aby zbudowały fort w Buhen obok drugiej katarakty Nilu.  @PNa północy nawiązaliśmy kontakty z Enkomi, ludem z Cypru. Ich ziemie obfitują w miedź, którą chcemy zakupić. Jednak dzięki niedawno założonym egipskim kopalniom w Serabit Khadim na ziemiach Siani, możemy zaopatrzyć nasz kraj w miedź dużo taniej. Dostawy z Serabit Khadim są nieregularne z powodu ciągłych ataków ze strony Beduinów i Kanaenejczyków i nie jesteśmy pewni, czy nasze wojska tam się utrzymają.  @PMiejsce pochówku Faraona jest konstruowane obecnie w Dahshur. Powinieneś czasami wysłać tam transport piaskowca, aby wesprzeć ten wielki projekt."
        }
    }
    message_history_north_dahshur {
        id: 215,
        type: 3,
        size [40, 30]
        title {
            text: "Północny Dahshur",

        }
        subtitle {
            text: "Prawdziwa Piramida",

        }
        content {
            text: "@PFaraon Snofru wprowadził ład i porządek w państwie, które rozwija się znakomicie pod jego mądrym panowaniem. Snofru chce rozpocząć budowę w Dahshur, jeszcze bardziej ambitną niż Zgięta Piramida, która została już ukończona. Królewscy architekci, mierniczy i inżynierowie są przekonani, że mogą zbudować obelisk, który będzie wspinał się prostą krawędzią w górę i łączył z trzema wierzchołkami idealnych trójkątów. Jeśli to się powiedzie będzie to pierwsza prawdziwa Piramida!    @PŻona Faraona, królowa Hetehptutajs, urodziła mu niedawno syna 'Khufu'. Ludzie już teraz boją się dnia, kiedy zacznie im przewodzić, gdyż Horus zapowiedział, iż nie będzie on tak litościwym panem jak jego ojciec i choć doprowadzi państwo do chwały, będzie tyranem. @PMusisz pozyskiwać drewno z Byblos, ponieważ Twoi stolarze potrzebować go będą do budowy ramp, aby dotrzeć do szczytu piramidy."
        }
    }
    message_history_iunet {
        id: 216,
        type: 3,
        size [40, 30]
        title {
            text: "Iunet",

        }
        subtitle {
            text: "Obrona Egiptu",

        }
        content {
            text: "@PFaraon Khufu objął tron i tak jak przepowiedział Horus i Ra, ludzie zaczęli odczuwać jego twardą rękę. @PKhufu rozkazał królewskiemu gubernatorowi wysłać wojska do Iunet, by bronić ziem najechanych przez Kuszytów. Iunet może się wyżywić dzięki rybołówstwu, ale jeśli wróg zaatakuje od strony wody, może odciąć miasto od żywności. Musisz więc wysłać flotę do ochrony brzegów. Dostarczone przez Ciebie bydło może okazać się jedynym pożywieniem obrońców, chociaż stada wymagają słomy, a trudno jest tam uprawiać zboże. Powinieneś wyszukać miasta handlujące słomą, bo będziesz jej potrzebował do wypalania cegieł na grobowce. @PMiasto Byblos w Libanie, kraina cedrów, zaczęło handlować z wielkimi imperiami wschodu - Assyrią, Ur i Mezopotamią, położonymi pomiędzy rzekami Tygrysem i Eufratem. Handlując luksusowymi towarami miasto Iunet będzie się rozwijało szybko. @PW stolicy Egipcjanie oddają się namiętnie grze w senet. Zbierają się oni w karczmach i przy kuflu piwa topią swoje smutki i żale wywołane tyranią Khufu. @PFaraon rozkazał wykopanie licznych kamieniołomów w okolicach An, w Delcie, aby wydobywać zapasy białego piaskowca. Tylko bogowie znają zamiary Faraona. Mówi się, że planuje on olbrzymią budowlę na nizinie koło Rostji, która ma przyćmić dokonania jego ojca, dobrego i mądrego Snofru."
        }
    }
    message_history_on {
        id: 217,
        type: 3,
        size [40, 30]
        title {
            text: "An",

        }
        subtitle {
            text: "Kość słoniowa ze wschodu",

        }
        content {
            text: "@PFaraon Khufu objął tron i zgodnie z przepowiednią Horusa i Ra, ludzie zaczęli odczuwać jego twardą rękę. @PFaraon rozkazał wykopanie licznych kamieniołomów w okolicach An, w Delcie, aby wydobywać zapasy białego piaskowca. Tylko bogowie znają zamiary Faraona. Mówi się, że planuje on olbrzymią budowlę na nizinie koło Rostji, która ma przyćmić dokonania jego ojca, dobrego i mądrego Snofru. @PMiasto Byblos w Libanie, kraina cedrów, zaczęło handlować z wielkimi imperiami wschodu - Assyrią, Ur i Mezopotamią, położonymi pomiędzy rzekami Tygrysem i Eufratem. Handlując luksusowymi towarami miasto Iunet będzie się szybko rozwijało. @PKhufu rozkazał królewskiemu gubernatorowi wysłać wojska do Iunet, by bronić ziem najechanych przez Kuszytów. Iunet może się wyżywić dzięki rybołówstwu, ale jeśli wróg zaatakuje od strony wody, może odciąć miasto od żywności. Musisz więc wysłać flotę do ochrony brzegów. @PW stolicy Egipcjanie oddają się namiętnie grze w senet. Zbierają się oni w karczmach i przy kuflu piwa topią swoje smutki i żale wywołane tyranią Khufu."
        }
    }
    message_history_rostja {
        id: 218,
        type: 3,
        size [40, 30]
        title {
            text: "Rostja",

        }
        subtitle {
            text: "Wielka piramida i Sfinks",

        }
        content {
            text: "Faraon Khufu ujawnił swoje plany, a ludzi ogarnął strach. Faraon przeklina Twoją rodzinę, bo chociaż mianowano cię Nomarchą, to jesteś oskarżony o kierowanie budową dotychczasowych piramid.   @PFaraon chce spocząć wśród wielkiego kompleksu piramid na nizinie obok miasta Rostja. Jego sarkofagi mają być wykonane z litego granitu, a barka z drogocennego libańskiego cedru. Obok piramidy faraona ma powstać mniejsza, dla Khafry - jego syna, który dorównuje mu bezwzględnością, lecz nie umysłem. Khafra również żąda, by jego oblicze było uwiecznione w skale wykutej na podobieństwo sfinksa o ciele lwa i obliczu człowieka. @PAby móc prowadzić prace budowlane zakrojone na tak szeroką skalę musisz założyć osadę w Rostji. Chociaż będzie to wielki wyzwanie, a warunki skrajne, Twoim jedynym celem jest doprowadzenie projektu do końca. @PZostanie Ci dostarczony biały piaskowiec lecz w niewystarczającej ilości. Resztę musisz dokupić z własnych funduszy. @PFaraon powierza Ci jednego ze swych królewskich nomarchów i trzy zadania. Musisz wykazać się wielkim poświęceniem i osiągnąć sukces... nie zważając na koszt."
        }
    }
    message_history_bahariya_oasis {
        id: 219,
        type: 3,
        size [40, 30]
        title {
            text: "Oaza Bahariya",

        }
        subtitle {
            text: "Zachodnia Pustynia",

        }
        content {
            text: "@PRządy Khufu i Khafra dobiegły końca, a wraz z nimi skończyła się czwarta dynastia. Khentkaues, daleka krewna rodziny wydała na świat Userkafa, tak więc linia królewska nie została przerwana. Wraz z Userkafem zaczęła się piąta dynastia, która przyniosła wiele zmian. @PUserkaf zdecentralizował władzę i zagwarantował większą swobodę lokalnym państewkom. Nomarchowie mogli sami prowadzić swą politykę. Faraon nie budował sobie wielkiego grobowca, miał bowiem inne plany względem Ciebie. @PBoskim opiekunem faraona jest Ra, bóg Słońca i królestwa. Nowy Faraon chciał ogłosić jego władzę w całym królestwie. Wiele Świątyń Słońca już od dawna znaczyło krajobraz Egipski, ale Faraon postanowił rozszerzyć wpływy Ra na całe państwo. @PChcąc wykonać jego rozkaz musisz budować ufortyfikowane siedliska w oazie Bahariya, daleko na Zachodniej Pustyni. Używaj wody roztropnie, bo jest ona poszukiwana przez wszelkie żyjące na pustyni stworzenia. Strzeż się również ataków wojowników libijskich i Beduinów. Ufortyfikuj się dobrze i użyj do tego wszelkich dostępnych surowców."
        }
    }
    message_history_djedu {
        id: 220,
        type: 3,
        size [40, 30]
        title {
            text: "Djedu",

        }
        subtitle {
            text: "Świątynia Słońca",

        }
        content {
            text: "@PRządy Khufu i Khafra dobiegły końca, a wraz z nimi skończyła się czwarta dynastia. Khentkaues, daleka krewna rodziny wydała na świat Userkafa, tak więc linia królewska nie została przerwana. Wraz z Userkafem zaczęła się piąta dynastia, która przyniosła wiele zmian.   @PUserkaf zdecentralizował władzę i zagwarantował większą swobodę lokalnym państewkom. Nomarchowie mogą sami prowadzić swą politykę. Faraon nie buduje sobie wielkiego grobowca, ma bowiem względem Ciebie inne plany. @PBoskim opiekunem faraona jest Ra, bóg Słońca i królestwa. Nowy Faraon zamierza ogłosić jego władzę w całym królestwie. Wiele Świątyń Słońca już od dawna znaczyło krajobraz egipski, ale Faraon postanowił rozszerzyć wpływy Ra na całe państwo. @PJak większość delt, Djedu jest bogata w ryby, ale nie posiada zbyt wielu surowców. Piaskowiec będziesz musiał sprowadzać z kamieniołomów w An.  @PNajpierw musisz oczyścić i zrównać ziemię pod Świątynię Słońca. Upewnij się, że starczy Ci drogocennego drewna. Behdet i Abjedu potrzebują zawsze ogromnych ilości drewna i dziczyzny, więc handel z nimi powinien pomóc sfinansować koszty budowli."
        }
    }
    message_history_dunqul {
        id: 221,
        type: 3,
        size [40, 30]
        title {
            text: "Dunqul",

        }
        subtitle {
            text: "Zagrożenie ze strony Kuszytów",

        }
        content {
            text: "@PPepi objął tron i nagrodził Ciebie i Twoją rodzinę tytułem kanclerzy. Jego 94-letnie panowanie było najdłuższym w całej znanej nam historii, ale miało też swoją cenę. @PWładza centralna wciąż słabła, a lokalni przywódcy stawali się coraz silniejsi. Zbiory w niektórych rejonach okazały się dużo mniejsze niż oczekiwano, a niektóre obszary zagrożone są głodem. Niegdyś piękne miasto Men-nefer, chyli się teraz ku upadkowi. Mędrcy mówią, że nadciągają ciężkie czasy. @PSilni sąsiedzi szykują się do ataku na Egipt i chcą wykorzystać jego słabość. Przyczółek w Buhen jest otoczony przez żołnierzy Kuszytów wysłanych z Kermy, największego nieegipskiego miasta w Afryce. Kuszyci żądają hołdu, a najmniejsza prowokacja może spowodować ich atak. Nubia też chce wypowiedzieć wojnę i odzyskać utracone niegdyś ziemie.  @PJeśli Egipt ma przetrwać, musisz zrobić wszystko co w Twojej mocy, aby utrzymać szlaki handlowe i aby towary mogły napływać do Egiptu. Utrzymaj przyczółek w Selimie. Pepy, który przygotowuje się już na opuszczenie świata żywych żąda kamienia na budowę piramidy, a inne miasta, którym brak żywności, oglądają się w Twoją stronę. @PUżywaj z rozwagą swych surowców. W oazach występuje cenne drewno, ale niektóre lasy muszą zostać wycięte dla uzyskania dostępu do wody..."
        }
    }
    message_history_dakhla {
        id: 222,
        type: 3,
        size [40, 30]
        title {
            text: "Dakhla",

        }
        subtitle {
            text: "Szlak karawan",

        }
        content {
            text: "@PPepi objął tron i nagrodził Ciebie i Twoją rodzinę tytułem Kanclerzy. Jego 94-letnie panowanie było najdłuższym w całej znanej nam historii, ale miało też swoją cenę. @PWładza centralna wciąż słabła, a lokalni przywódcy stawali się coraz silniejsi. Zbiory w niektórych regionach okazały się dużo mniejsze niż oczekiwano, a niektóre obszary zagrożone są głodem. Niegdyś piękne miasto Men-nefer, chyli się ku upadkowi. Mędrcy mówią, że nadciągają ciężkie czasy. @PSilni sąsiedzi szykują się do ataku na Egipt i chcą wykorzystać jego słabość. Przyczółek w Buhen jest otoczony przez żołnierzy Kuszytów wysłanych z Kermy, największego nieegipskiego miasta w Afryce. Kuszyci żądają hołdu, a najmniejsza prowokacja może spowodować ich atak. Nubia też chce wypowiedzieć wojnę i odzyskać utracone niegdyś ziemie.  @PJeśli Egipt ma przetrwać, musisz zrobić wszystko co w Twojej mocy, aby utrzymać osadę w Oazie Dakhla. W oazach występuje cenne drewno, ale niektóre lasy muszą zostać wycięte dla uzyskania dostępu do wody... Pamiętaj, by importować heban z terenów afrykańskich. Pepy, który przygotowuje się już na opuszczenie świata żywych żąda cegieł na budowę piramidy, a inne miasta, którym brakuje żywności oglądają się w Twoją stronę."
        }
    }
    message_history_thinis {
        id: 223,
        type: 3,
        size [40, 30]
        title {
            text: "Thinis",

        }
        subtitle {
            text: "Wojna domowa",

        }
        content {
            text: "Dawne czasy minęły bezpowrotnie, a ludzie obawiają się, że Egipt już nigdy nie odzyska swej świetności. Ozyrys odwrócił się od swych wyznawców - mizerne wylewy nie zapewniły plonów, a ludzie głodują. Niekwestionowana niegdyś władza faraonów teraz została zastąpiona przez lokalnych przywódców, dbających jedynie o własne interesy. @PDwie rodziny szlacheckie podźwignęły się z chaosu i starają się odzyskać kontrolę nad państwem. Henen-nesw żąda osadzenia go na tronie i uznania prawowitym spadkobiercą rodu. Jest okrutny i nie dąży do ulżenia doli swych poddanych. Na południu, w mieście Waset, powstała rodzina z domu Inyotef. Zrobiła wiele by zjednoczyć południe, a teraz Henen-nesw wciąga Waset w bratobójczą wojnę domową o kontrolę nad Egiptem. @PPokazując swą łaskę Inyotefs powierzył Ci jedno z najstarszych miast w Egipcie - Thinis. W zawierusze wojennej przetrwały jedynie dwa budynki: świątynia Ozyrysa i rezydencja. Inyotefs zarządził, że jeśli budynki te zostaną zniszczone, nie przekaże na ich odbudowę żadnych środków. Władcy Waset rozważają odbudowę Thinis i chcą przeznaczyć na to pieniądze, nawet w tak ciężkich czasach. Przywróć dawny blask miastu Thinis i zbierz flotę, by broniła je przed najazdem rodu Henen-nesw i miast Sauty, Nekhen i Khmun. Strzeż się władców Henen-nesw: domagają się od Ciebie złożenia hołdu, aby sprawdzić Twą lojalność. Uważaj również na Nubijczyków, którzy staja często po stronie tego, kto im więcej zapłaci i chętnie skorzystają ze słabości Egiptu."
        }
    }
    message_history_waset {
        id: 224,
        type: 3,
        size [40, 30]
        title {
            text: "Waset",

        }
        subtitle {
            text: "Wojna domowa",

        }
        content {
            text: "Dawne czasy minęły bezpowrotnie, a ludzie obawiają się, że Egipt już nigdy nie odzyska swej świetności. Ozyrys odwrócił się od swych wyznawców - mizerne wylewy nie zapewniły plonów, a ludzie głodują. Niekwestionowana niegdyś władza faraonów teraz została zastąpiona przez lokalnych przywódców, dbających jedynie o własne interesy. @PDwie rodziny szlacheckie podźwignęły się z chaosu i starają się odzyskać kontrolę nad państwem. Henen-nesw żąda osadzenia go na tronie i uznania prawowitym spadkobiercą rodu. Jest okrutny i nie dąży do ulżenia doli swych poddanych. Na południu, w mieście Waset, powstała rodzina z domu Inyotef. Zrobiła wiele by zjednoczyć południe, a teraz Henen-nesw wciąga Waset w bratobójczą wojnę domową o kontrolę nad Egiptem. @PInyotefs, zajęty walką z Henen-nesw powierzył Ci swoje rodzinne miasto Waset. Jeśli wyprawa Inyotefsa się powiedzie i wzrośnie jego reputacja w Egipcie, Waset, które prawdopodobnie zostanie stolicą królestwa, będzie przykładem dla innych miast, wspomagając zagrożonych swoją silną armią. Dysponując niewielkimi ilościami surowców zbuduj Świątynię Słońca i piramidę, by pokazać Egipcjanom chwałę Inyotefsa. @PWaset nie jest odporne na ataki. Rodzina Henen-nesw i osoby jej lojalne mogą Ci czasem zagrażać, a przywódca rodu będzie próbował wydrzeć pieniądze ze skarbca miasta. Aby się obronić, zbuduj silną armię i flotę, która także innym pomoże obronić się przed atakami."
        }
    }
    message_history_kebet {
        id: 225,
        type: 3,
        size [40, 30]
        title {
            text: "Kebet",

        }
        subtitle {
            text: "Zjednoczenie",

        }
        content {
            text: "Dokonania Twojego rodu podczas wojny domowej zostały zauważone. Ja, Faraon Mentuhotep, mianuję Ciebie i twą rodzinę wezyrami. Nie ma nikogo w Egipcie, komu ufałbym bardziej niż Tobie. Teraz, gdy królestwa Górnego i Dolnego Egiptu są zjednoczone, a stolica Waset rozwija się, potrzebuję twej pomocy w rządzeniu Królestwem. @PZjednoczony Egipt może być miejscem waśni i potyczek wielu sfer o różnych interesach, zwłaszcza na obszarach lojalnych niegdyś Henen-neswowi. Aby pomóc umocnić kraj, chcę byś odbudował i bronił miasto Kebet. Kebet powinno być wspaniałym miastem, które pokaże mieszkańcom królestwa co można osiągnąć w czasach mego panowania. Miasto jest narażone na częste ataki lojalnych miast, takich jak Khmun, musisz więc zapewnić mu ochronę. @PGłód wciąż gnębi kraj, a częste prośby o żywność innych miast wciąż do Ciebie napływają. Odpowiadaj na te rozrywające serca wołania tak szybko jak możesz, dzięki czemu Egipt pozna moją życzliwość i poświęcenie najbardziej zaufanego z moich wezyrów. @PWiem, że proszę o wiele, ale w całym Egipcie nie ma nikogo innego, kto mógłby wypełnić to zadanie."
        }
    }
    message_history_menat_khufu {
        id: 226,
        type: 3,
        size [40, 30]
        title {
            text: "Menat Khufu",

        }
        subtitle {
            text: "Zjednoczenie",

        }
        content {
            text: "Osiągnięcia twojej rodziny w czasie wojny domowej zostały zauważone. Ja, Faraon Mentuhotep, nagradzam Cię tytułem wielkiego wezyra.  Nikomu nie ufam bardziej niż tobie. Teraz, gdy oba Królestwa są zjednoczone, a stolica w Waset rozwija się, potrzebuję Ciebie byś umocnił moją pozycję w całym królestwie. @PEgipt jest wciąż narażony na wewnętrzne niepokoje, zwłaszcza na obszarach wiernych niegdyś władcom Henen-nesw. Aby pomóc umocnić mą władzę w całym królestwie, pragnę byś odbudował i bronił miasta Menat Khufu, które jakże ucierpiało podczas wojny domowej. Menat Khufu niech będzie miastem wielkim i pięknym, przypominającym obywatelom Egiptu o mej potędze.   @PPGłód nadal prześladuje kraj, dlatego otrzymasz wiele próśb o pomoc żywnościową. Odpowiedz szybko na te rozdzierające serce wołania, żeby Egipt poznał moją łaskawość i poświęcenie najwierniejszego z moich wezyrów. @PMam jeszcze jedną prośbę: Wybuduj granitowy obelisk, który będzie świadczył o wszystkim co zrobiłem dla tego kraju w moim życiu. @PWiem, że proszę o wiele, ale wiem również, że jesteś jedyną osobą, która może sprostać temu wyzwaniu."
        }
    }
    message_history_itjtawy {
        id: 227
        type: 3
        size [40, 30]
        title { text: "Itjtawy", pos [50, 80] }
        subtitle { text: "Nowa stolica", pos [10, 30] }
        content {
            text: "O wielki Faraonie, ulubieńcu Ra, jakże musisz być szczęśliwy. Twoje dojście do tronu to szczyt marzeń! Wraz z objęciem władzy przez Twoją rodzinę, Egipt może się odrodzić i będzie można zapomnieć o okropnościach wojny domowej. @PNa dobry początek powinieneś wybudować nową, wspaniałą stolicę. Itjawy, bogata w surowce naturalne, znakomicie się do tego nadaje. Korzystając z bogactw tej krainy możesz zbudować miasto godne męstwa i oddania twego rodu. @PAby nie dopuścić by czyny twojej wielkiej dynastii poszły w zapomnienie, wybuduj dwie piramidy dla siebie i Twojej rodziny oraz strasznego sfinksa, który będzie sprawował wartę nad twym grobem. Rodzina tak bohaterska właśnie na to zasługuje. @PPamiętaj że niektórzy obywatele kwestionują legalność twej władzy. Wielu nadal odczuwa skutki głodu i rozpuszcza pogłoski, że przywłaszczyłeś sobie tron. Ulżyj im w ich kłopotach, pomóż odbudować domy, a zaskarbisz sobie ich wierność. Pomóż im jak tylko możesz najlepiej aby nie wystąpili zbrojnie przeciw tobie."
        }
    }
    message_history_iken {
        id: 228,
        type: 3,
        size [40, 30]
        title {
            text: "Iken",

        }
        subtitle {
            text: "Do Nubii",

        }
        content {
            text: "Kiedy już zjednoczyłeś Egipt, Twój dwór i ja, twój zaufany minister, radzimy Ci abyś poszerzył nasze granice dalej na południe. Suche koryto w Allaqui obfituje w złoto, a potężne miasto i Twoja rezydencja z pewnością powstrzymają Nubijczyków przed atakiem. Uważaj jednak na Kuszytów. Są jeszcze groźniejszym przeciwnikiem niż Nubijczycy i użyją swych szabli i mieczy aby zmusić Cię, o Faraonie, do opuszczenia ich królestwa. @PBy dać wyraz twej obecności w Nubii wybuduj wielki obelisk, który będzie świadczyć o potędze Egiptu. Będzie symbolizować korzyści jakie przyniesie Nubijczykom egipskie zwierzchnictwo i przypomni o twojej obecności.    @PW czasie gdy pochłaniają cię sprawy Iken nie zapominaj o swym zamiarze budowy portu na Morzu Czerwonym w Sawu. Sawu potrzebuje pomocy faraona i nie zawaha się o nią poprosić. Jeżeli Sawu się rozwinie będzie dostarczać miedź z której wykuwa się broń."
        }
    }
    message_history_sawu {
        id: 229,
        type: 3,
        size [40, 30]
        title {
            text: "Sawu",

        }
        subtitle {
            text: "Nad brzegami Morza Czerwonego",

        }
        content {
            text: "O królu dwóch krain! Teraz kiedy zjednoczyłeś Egipt musimy rozwinąć stosunki handlowe z miastami na całym świecie aby zwiększyć bogactwo Egiptu. @PPonieważ twoim ludziom lepiej się wiedzie, domagają się bardziej egzotycznych towarów. Znudziły im się już biżuteria i powszechnie-dostępne artykuły. Teraz domagają się rarytasów takich jak kadzidła. Dwór i ja, twój zaufany minister, radzimy założyć port na Morzu Czerwonym w Sawu. Z Sawu szlak handlowy prowadzi do Punt skąd można importować najlepsze kadzidło na świecie, ale po wysokiej cenie. @POprócz tego, że w Sawu znajdują się umiarkowane ilości złota i rudy miedzi, miasto utrzymuje się z produkcji różnych artykułów. Spore zyski miasto czerpie z importu surowców naturalnych i eksportu wyprodukowanych towarów.  @PPodczas gdy Ty zajmujesz się Iken, jeden z Twoich nomarchów zakłada nowe centrum handlowe w Nubii. Jego miasto Sawu może być zaatakowane, przygotuj się więc mój Faraonie na wysłanie mu pomocy. @PRządzona przez Ciebie Sawu staje się jednym z najpiękniejszych miast w Królestwie, dobrym na miejsce spoczynku dla ciebie i twojej rodziny. Kiedy już wybudujesz port, nie zapomnij przygotować sobie miejsca na życie pośmiertne. Mauzoleum i piramida będą wspaniałą kwaterą dla Ciebie i twojej rodziny kiedy wejdziesz na Pole Trzcin."
        }
    }
    message_history_heh {
        id: 230,
        type: 3,
        size [40, 30]
        title {
            text: "Heh",

        }
        subtitle {
            text: "Zagrożenie",

        }
        content {
            text: "Najjaśniejszy Faraonie, wszystko o co twoja rodzina walczyła tak zaciekle jest w niebezpieczeństwie. Nubijska flota patroluje Nil uderzając w samo serce państwa egipskiego, plądrując zarówno miasta jak i wsie. Nubijczycy atakują też statki handlowe, z których kradną towary. Aby pomóc północnym miastom odeprzeć nieprzyjaciela wyślij wojsko i okręty tam gdzie jest to konieczne. @PBy uniemożliwić Nubijczykom ponowny najazd na nasze wody, Twoi doradcy wojskowi radzą abyś wybudował kompleks fortów między drugą a trzecią kataraktą Nilu. Forty stanowić będą ścianę odpychającą Nubijczyków na południe.    @PSukces w konflikcie z Nubijczykami zależy od zdobycia miasta Baki. Baki jest miastem bogatym, a opanowanie go sparaliżuje nubijską gospodarkę. Kiedy opanujesz miasto możesz rozpocząć import piaskowca na swoje mauzoleum. Będzie ono przypominać o twojej dominacji nad niepokornymi Nubijczykami.     @PCzeka na Ciebie jeszcze wiele innych wyzwań zanim uchronisz Egipt przed Nubijczykami. Zwróć uwagę, o Wcieleniu Horusa, na burzę rodzącą się na wschodzie. Tętent kopyt słychać w całej Kanaan, a szybkie jak błyskawica rydwany niszczą wszystko co spotkają na drodze. Te rydwany, jakich nie widziało oko ludzkie to pojazdy Hyksosów. Chmury zauważono już na egipskim horyzoncie, dlatego powinieneś przygotować się na nadchodzące niebezpieczeństwo."
        }
    }
    message_history_bubastis {
        id: 231,
        type: 3,
        size [40, 30]
        title {
            text: "Bubastis",

        }
        subtitle {
            text: "Miasto Bastet",

        }
        content {
            text: "Najjaśniejszy Faraonie, przy pomocy pewnych szlaków handlowych powinniśmy pokazać Egiptowi co płynie z bogactwa i sukcesu. Bubastis jest idealnym miejscem na nowe miasto, z którego możemy bronić nasze cenne szlaki handlowe na wschód, a jednocześnie złożyć hołd bogini Bast, która opiekuje się Egiptem. @PMiasto Bastet musi być wyjątkowe. Musi być piękne jak kwiat lotosu; pełne rozrywki, szkół, bibliotek i świątyń. Jego mieszkańcy powinni być zaopatrzeni w towary luksusowe łącznie z importowanymi kadzidłami. Po zakończeniu budowy, Bubastis będzie perłą w koronie. @PW czasie budowy miasta zwróć uwagę na burzę rodząca się na wschodzie. Tętent kopyt słychać w całej Kanaan, a szybkie jak błyskawica rydwany niszczą wszystko co spotkają na drodze. Te rydwany, jakich nie widział jeszcze nikt to Hyksosi. Chmury zauważono już na egipskim horyzoncie. Powinieneś przygotować się na nadchodzące niebezpieczeństwo."
        }
    }
    message_history_khmun {
        id: 232,
        type: 3,
        size [40, 30]
        title {
            text: "Khmun",

        }
        subtitle {
            text: "Egipt odzyskany",

        }
        content {
            text: "O Królu dwóch krain, Egipt błaga o Twoją pomoc. Wrodzy Hyksosowie najechali nasz kraj i założyli swoją stolicę w Rowarty. Z Rowarty sparaliżowali wiele naszych dróg handlowych. Musimy powstrzymać ich atak zanim będzie za późno.  @PJeśli jest to możliwe, wielki Faraonie, powinniśmy odzyskać Khmun, które zaatakowali ci podli najeźdźcy. Powinniśmy także zbudować silną armię i flotę, gdyż być może będziemy musieli wspomóc naszych rodaków z południa w odparciu najazdu. Zwrócą się oni do Ciebie, synu Ra, o pomoc. Ale teraz my też mamy nową broń; nasi mądrzy dowódcy wojskowi stali się biegli w używaniu straszliwego rydwanu, który skierujemy przeciwko naszym wrogom i odepchniemy ich od nas. Kiedy tego dokonamy powinniśmy zbudować fort w Sinai nad Sharuhen, aby zabezpieczyć się przed inwazją od wschodu.   @PGdybyśmy mieli kłopoty tylko na północy! Z naszej południowej granicy donoszą, że Nubijczycy po raz kolejny korzystają na chaosie w Egipcie i że zajęli ponownie południowe miasta Iken i Kheh. Pamiętając o tej stracie musimy jednak najpierw wyprzeć Hyksosów z ich pozycji, abyśmy mogli zająć się południem. @PHyksosowie to najbardziej pogańscy najeźdźcy. Właśnie dowiedzieliśmy się, że zbezcześcili piramidę w Khmun. Ukradli wszystkie środki jakie pochowany Faraon potrzebuje na Polu Trzcin. Musimy dostarczyć więc nowych dóbr aby pochowany tu Faraon mógł się cieszyć życiem wiecznym."
        }
    }
    message_history_sauty {
        id: 233,
        type: 3,
        size [40, 30]
        title {
            text: "Sauty",

        }
        subtitle {
            text: "Egipt odzyskany",

        }
        content {
            text: "O Królu dwóch krain, Egipt błaga o Twoją pomoc. Mieszkańcy wrogiego Hyksos najechali nasz kraj i założyli swoją stolicę - Rowarty. Z Rowarty sparaliżowali wiele naszych dróg handlowych. Musimy powstrzymać ich atak zanim będzie za późno. @PTutaj w Sautcie jesteśmy bezpieczni na wypadek nagłego ataku, mimo tego, że najeźdźcy żądają haraczu. Być może będziemy musieli dostarczyć naszym sojusznikom na północy wojsko i broń, aby pomóc odeprzeć inwazję Hyksos. Oni zwrócą się do Ciebie o pomoc, Wielki Faraonie. Ale teraz my też mamy nową broń, nasi mądrzy dowódcy wojskowi stali się biegli w używaniu straszliwego rydwanu, który skierujemy przeciwko naszym wrogom i odepchniemy ich od nas.  @PGdybyśmy mieli kłopoty tylko na północy! Z naszej południowej granicy donoszą, że Nubijczycy po raz kolejny wykorzystali chaos w Egipcie i ponownie zajęli południowe miasta Iken i Heh. @PJeżeli Egipt ma przetrwać te burzliwe chwile, wiele będą musieli włożyć w to wysiłku generałowie na lądzie i na rzece. Aby zdopingować Twoich dwóch najlepszych generałów, przyrzekliście wybudować każdemu z nich własną piramidę, równie efektowną jak Wasza. Traktując Waszą obietnicę poważnie, dzielnie walczą używając całej swej mocy.  @PJeżeli jest to możliwe wybuduj trzy wspaniałe piramidy, jedną dla siebie i po jednej dla każdego z generałów. Te trzy piramidy zajmą dużo miejsca, więc będziesz musiał poświęcić drogocenne surowce, żeby je wznieść. Być może będziesz musiał rozszerzyć miasto na drugi brzeg Nilu, aby uzyskać surowce potrzebne do dalszego rozwoju miasta."
        }
    }
    message_history_byblos {
        id: 234,
        type: 3,
        size [40, 30]
        title {
            text: "Byblos",

        }
        subtitle {
            text: "Ekspansja i podbój",

        }
        content {
            text: "Egipt wybrnął z niedawnych kłopotów na nowo wzmocniony. Byblos ze swoimi bujnymi lasami i bogatymi źródłami miedzi jest nasz. Z Twoją obecnością, miasto z pewnością będzie się wspaniale rozwijać i powstanie Nowe Królestwo.  @PAh, jakiego niepokojącego odkrycia dokonaliśmy po podboju Byblos! Hetyci, nowy, groźny lud rozprzestrzenił się na większości terytorium Azji, a niektórzy twierdzą, że ich imperium może rywalizować pod względem wielkości z naszym. Teraz skierowali swoje pożądliwe oczy na bogactwa Byblos. Jeżeli nie będziemy dobrze przygotowani na ich atak to możemy je łatwo utracić. @PPrzygotowując się do spotkania z Hetytami musimy przedstawić Byblos jako miasto Egipskie. Z Twoim błogosławieństwem, o Faraonie, wzniesiemy serię trzech obelisków, dwa małe i jeden duży, głoszących Twoją władzę i siłę w najdalszych zakątkach Twojego Imperium. Te potężne monumenty będą przypominać mieszkańcom Byblos o tym, komu mają być lojalni.  @PKiedy zajmujemy się sprawami Byblos, inne regiony są wciąż narażone na atak. Nubijczycy przesunęli się na północ aż do pierwszej katarakty, więc musimy pomóc naszym sojusznikom w ich odparciu. Z Rowarty donoszą o nowym, tajemniczym wrogu, Ludziach Morza. Trzeba zniszczyć obydwu wrogów, jeśli Egipt ma zdobyć chwałę. Żeby pokazać swoją siłę, wyślij wojsko i okręty na nasze wezwanie."
        }
    }
    message_history_baki {
        id: 235,
        type: 3,
        size [40, 30]
        title {
            text: "Baki",

        }
        subtitle {
            text: "Chwała Egiptu",

        }
        content {
            text: "Po tym jak szczęśliwie wypędziliśmy najeźdźców z Hyksos z kraju, nasza ziemia jest gotowa na ponowne narodzenie. Nowe Państwo będzie jeszcze potężniejsze od dotychczasowego. Najbardziej nobliwy Faraonie, Baki jest idealnym miejscem do rozpoczęcia budowy tego królestwa. Można użyć dużych ilości złota, które się tam znajdują, żeby zapłacić za Twój nowy wizerunek Egiptu.  @PMimo tego że Egipt jest u progu wielkości pozostaje kilka denerwujących problemów. Wiele miast nadal odbudowuje się ze zniszczeń spowodowanych przez Hyksos i może potrzebować pomocy Faraona. W innych regionach nadal atakują starzy wrogowie Egiptu, a nowi, tacy jak Ludzie Morza najeżdżają nasze północne wybrzeże. Musisz być przygotowany do obrony pozostałych miast egipskich przed naszymi wrogami, zarówno starymi jak i nowymi.  @PPotęga Egiptu umacnia się i wiele miast jest gotowych na rozwój handlu. Niektóre z tych miast znają nasze obyczaje i zauroczone Twoją siłą uważają się za egipskie. Inne zaś są obce dla nas i handlują z nami po raz pierwszy.  Dla chwały Egiptu wykorzystaj te układy, aby dostarczyć Twoim ludziom wszystko czego zapragną.  @PAby wprowadzić nową erę, królewscy architekci pragną zbudować dwie piramidy i wspaniałe mauzoleum dla Ciebie. Będą one symbolizować bogactwo i potęgę, którą przyniosłeś do Egiptu."
        }
    }
    message_history_rowarty {
        id: 236,
        type: 3,
        size [40, 30]
        title {
            text: "Rowarty",

        }
        subtitle {
            text: "Ludzie Morza",

        }
        content {
            text: "O Najjaśniejszy Panie, nasza pozycja w Azji jest silna i niezagrożona, a nasze granice znowu sięgają aż po Nubię. Niestety kłopoty na północnym wybrzeżu narastają. Ludzie Morza stają się coraz bardziej agresywni, bezkarnie napadają na nasze miasta. Tylko Twoja obecność Faraonie zapewni pobicie tego groźnego i sprytnego wroga. Jeżeli zaangażujesz flotę wspartą przez silną armię z pewnością pokonamy Ludzi Morza. @PPodczas gdy walczysz z Ludźmi Morza, Twoi odważni nomarchowie podbijają świat. Jeżeli odniosą sukcesy, Egipt będzie rządził terenem od okolic wielkiej rzeki Eufrat w Azji, aż po rozległe kuszyckie miasto Kerma na południu. Jeśli nomarchowie zwyciężą, Twoja dynastia zapisze się w historii jako najpotężniejsza rządząca Egiptem.  @PTwoje rozległe wpływy zostały zaobserwowane przez Mykeny, nowego partnera handlowego z dalekich stron. Król Myken dowiedział się o świetności i bogactwie Egiptu i życzy sobie handlować z nami. O Faraonie, jeżeli się zgodzisz otworzyć tę drogę handlową, Twoi poddani będą mieli zapewnione takie egzotyczne towary, jakich jeszcze nie widzieli.  @PŻeby urządzić Twojej rodzinie życie pośmiertne, musisz wybudować dwa imponujące mauzolea i wspaniałą, ceglaną piramidę. Te monumenty będą wszystkim przypominać o Twoich czynach zarówno na polu bitwy, jak i poza nim."
        }
    }
    message_history_hetepsensusret {
        id: 237,
        type: 3,
        size [40, 30]
        title {
            text: "Hetepsensusret",

        }
        subtitle {
            text: "Chwała Faraona",

        }
        content {
            text: "Łaskawy Faraonie, Ty przywróciłeś pokój i rozkwit naszemu narodowi. Pod Twoimi mądrymi rządami Egipt stał się ponownie silnym i wspaniałym krajem. Wszyscy nomarchowie są Ci lojalni i nie grozi nam żadne niebezpieczeństwo.   @PPo tym jak wykonałeś wszystko co Twoja rodzina zaplanowała wiele lat temu, nadszedł czas żeby utrwalić zdobycze Twojej wielkiej dynastii. Aby tego dokonać konieczne jest wybudowanie najwspanialszej piramidy, jaką Egipt kiedykolwiek widział, większej nawet od piramidy Khufu w Rostja. Członkowie Twojej szacownej rodziny wiele poświęcili na długiej drodze do Twojej potęgi w Egipcie. Za swoje bohaterstwo powinni oni zostać również uhonorowani mauzoleum z piaskowca. @PIdealnym miejscem dla tych monumentów jest Hetepsensusret, w bogatym regionie Fajum. Stamtąd w trakcie budowy Twojej wielkiej piramidy będziesz mógł uczestniczyć we wszystkich pracach rządu i reagować na prośby o towary, których mogą potrzebować miasta."
        }
    }
    message_history_perwadjyt_3 {
        id: 238,
        type: 3,
        size [40, 30]
        title {
            text: "Perwadjyt",

        }
        subtitle {
            text: "Brzegi Nilu",

        }
        content {
            text: "@PZ pomocą Twojej rodziny udało się królowi Thinitów Hor-Aha zjednoczyć podwójne królestwa Górnego i Dolnego Egiptu, ogłosić się Faraonem całego Egiptu i założyć imponującą stolicę w Men-nefer. @PTwój Klan przeprowadził się po raz kolejny, tym razem do parnego regionu delty w dolnym Egipcie, znanym jako Perwadjyt. Okręty Kananejczyków ciągle zagrażają temu regionowi i być może będziesz musiał wysłać tam kilka swoich okrętów.  @PTwoja rodzina uzyskała imponującą pozycję. W związku z tym oczekuje się, że zanim opuścisz ten świat podejmiesz się wybudowania cudownego ceglanego grobowca, w którym umieści się Twoje ciało w drodze do życia pośmiertnego. @PJednak najpierw musisz wybudować farmy na brzegach Nilu, aby wykorzystać bogatą ziemię powstałą po corocznym wylewie. To umożliwi Twojemu ludowi rozwijać się i wzbogacać aby dokończyć ten święty monument. Ale uważaj, bo wiele niebezpieczeństw kryje się w życiodajnych wodach Nilu, np. zabójcze krokodyle i hipopotamy oraz przenoszące malarię moskity.  @L@LUprawa Nilu @PMusisz budować farmy dokładnie na mule osadzonym przez wylew, żeby wykorzystać jego zwiększoną urodzajność. W przeciwieństwie do większości farm, te na mule nie potrzebują ścisłego kontaktu z pracownikami, ale wymagają stałej pracy dowożonych z obozów pracy chłopów. Zbuduj obozy w pobliżu farm, aby chłopi nie musieli chodzić za daleko, żeby się do nich dostać. @G56 @L@L'Doroczne plony' @L@PCo roku Nil wylewa z brzegów i nawozi glebę bogatym, żyznym mułem. Chłopi zbierają doroczne plony zaraz przed wylewem i składają je w Twoich spichlerzach. Ponieważ jest tylko jeden zbiór w roku, musisz zapewnić odpowiednią ilość spichlerzy do magazynowania takiej ilości żywności, która wystarczy dla całego, rozrastającego się ludu."
        }
    }
    message_tutorial_food_or_famine {
        id: 239
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Żywność czy Głód?", pos [0, 15] }
        content {
            text: "@PRozrastająca się ludność potrzebuje stałego źródła żywności, nowej metody magazynowania i rozdzielania jej. Na niektóre zwierzęta jak np. strusie, które żyją w tym regionie, można polować. W spichlerzach magazynuje się dziczyznę i inną żywność, a bazary dostarczają żywność mieszkańcom wsi. Spichlerze umieść w pobliżu domostw, a miasto powinno zapewnić odpowiednia liczbę pracowników do ich obsługi. @L@LŁowy  @L@PZbuduj domek myśliwski blisko stada strusi, a łowcy wyruszą na poszukiwania zwierzyny. Jeśli im się powiedzie przyniosą zdobycz do domku, gdzie zostanie ona obrobiona, by później trafić do najbliższego spichlerza.   @PPracownicy bazaru oceniają potrzeby okolicy w której pracują, odbierają produkty z najbliższych spichlerzy i dostarczają je do domostw według potrzeb. @G60 @PBuduj spichlerze i bazary klikajac na ikonę 'struktur magazynowania i dystrybucji'. @G77 @L@PCelem tej misji jest transformacja 'szałasów' w 'skromne chałupy' zdatne do zamieszkania, która jest możliwa dzięki wyposażeniu ich w wodę i żywność z bazaru. Uwaga! Nie umieszczaj tych chałup blisko zabudowań przemysłowych, które utrudniają rozwój domostw i obniżają atrakcyjność okolicy. @PZ czasem nauczysz się jak można zwiększać atrakcyjność okolicy, ale na tym etapie nie umieszczaj domostw jedynie w pobliżu zabudowań przemysłowych. @L@LMinistrowie @L@LMasz do dyspozycji ministra żywności, który udziela porad. Z czasem będziesz mieć wielu doradców, którzy pomogą Ci zarządzać miastem. @G76  @L@PŻeby ich uruchomić kliknij na ikonę ('Ministrowie') albo na odpowiedni budynek."
        }
    }
    message_tutorial_entertainment {
        id: 240
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Rozrywka", pos [0, 15] }
        content {
            text: "Podczas gdy miasto coraz bardziej się rozwija, niektórzy obywatele mogą mieć ochotę 'trochę się rozerwać'. Szeroki asortyment rozrywek, który zwykle cechuje prawdziwie cywilizowane miasta jest tu ograniczony do żonglerów.  @L@LMiejsca rozrywki i Żonglerzy  @PŻongler potrzebuje miejsc do występów; najmniejsze nazywa się 'Stragan'. Zbuduj go na skrzyżowaniu, aby wystawiać przedstawienia oraz usytuuj obok szkołę dla żonglerów. Nie zapomnij o zakwaterowaniu dla nich i o osobach obsługujących te kwatery.  @PWyszkoleni żonglerzy będą występować na każdym pobliskim straganie i tym samym bawić okoliczną publiczność. @G61 @L@LSkontaktuj się ministrem rozrywki, aby poznać zapotrzebowanie na rozrywkę w mieście. Kliknij Nakładkę: Rozrywka, żeby ustalić, które domy mają 'dostęp do rozrywki'."
        }
    }
    message_gold_and_crime {
        id: 241,
        type: 2,
        message_type: 4,
        size [40, 30]
        title { text: "Złoto i przestępstwa" }
        content {
            text: "@L@L Kopalnie złota @L@PNa terenach skalistych szukaj rud metali, o których obecności świadczą błyszczące skrawki między skałkami. Aby wydobyć rudę zbuduj kopalnie w pobliżu żył.  @L@LPałac  @L@PW pałacu dokonujesz przeróbki złota, a także magazynujesz powstałe sztabki. Ponieważ w pałacu rezyduje rada miejska musi on być postawiony na terenie mającym dostęp do wód gruntowych.  @PPo postawieniu pałacu, górnicy będą dostarczać tam złoto do przeróbki na pieniądze liczone w 'debenach'.  @G54 @L@LPrzestępstwa  @L@PZ zapasami gotówki wiąże się ryzyko kradzieży. Policjanci mogą zapobiec stratom wynikającym z kradzieży przez patrolowanie ulic i powstrzymywanie napotkanych złodziejaszków. @G55 @L@PNajlepszym sposobem zapobiegania przestępczości jest dobre rządzenie ludnością, dostarczanie odpowiedniej ilości żywności, zapewnianie miejsc pracy i opieki zdrowotnej."
        }
    }
    message_farming_along_the_nile {
        id: 242,
        type: 2,
        message_type: 4,
        size [40, 30]
        title {
            text: "Rolnictwo nad Nilem",

        }
        content {
            text: "Rolnictwo nad Nilem @L@PMusisz budować farmy dokładnie na mule osadzonym przez wylew Nilu, żeby wykorzystać jego zwiększoną urodzajność. W przeciwieństwie do większości farm, te na mule powylewowym nie potrzebują ścisłego kontaktu z pracownikami, ale wymagają stałej pracy dowożonych z obozów pracy chłopów, którzy będą uprawiać pola. Zbuduj obozy pracy w pobliżu farm, żeby chłopi nie musieli chodzić za daleko, aby się do nich dostać. @G56 @L@PCo roku Nil wylewa z brzegów i użyźnia glebę bogatym, żyznym mułem. Chłopi zbierają doroczne plony zaraz przed wylewem i składają je w spichlerzach. Ponieważ jest tylko jeden zbiór w roku, musisz zapewnić odpowiednią ilość spichlerzy, aby magazynować taką ilość żywności, która wystarczy dla całego rozrastającego się ludu."
        }
    }
    message_developing_culture {
        id: 243,
        type: 2,
        message_type: 4,
        size [40, 30]
        title {
            text: "Rozwój kultury",

        }
        content {
            text: "Piwo  @LTwoi egipscy ziomkowie perfekcyjnie opanowali sztukę warzenia piwa. Farmy dostarczają ziarna do produkcji piwa, które magazynuje się w spichlerzach i rozprowadza przez pracowników bazaru.  @L@LBogowie  @LPatronem regionu jest Ra, ale ludzie modlą się również do Ozyrysa i Bastet. Dopilnuj, żeby w mieście było więcej świątyń Ra, ale nie zapominaj o innych bóstwach. Udostępnij mieszkańcom świątynie rożnych bóstw.      @L@LWięcej rozrywki  @LWyrafinowani Egipcjanie w czasie wolnym słuchają muzyki, a także oglądają występy żonglerów. Na małych straganach występować mogą wyłącznie żonglerzy, ale na estradach już żonglerzy i muzycy. Zbuduj estradę na skrzyżowaniu, a w pobliżu szkołę dla muzyków. Rozrywki podnoszą jakość życia w każdym mieście. @L@LPrawo i porządek @LSędzia, który nadzoruje sprawy z sądu, pomaga zmniejszyć ilość przestępstw. Wysłuchuje skarg i gwarantuje sprawiedliwość wydawanych wyroków."
        }
    }
    message_getting_started {
        id: 244,
        type: 2,
        message_type: 4,
        size [40, 30]
        title {
            text: "Początek",

        }
        content {
            text: "W pierwszej kolejności zaplanuj tereny mieszkalne i przemysł. Teraz wiesz czego ludzie potrzebują prócz jedzenia i picia. Jednak zanim pomyślisz o edukacji i handlu, musisz dać im miejsca, gdzie jest dostęp do naczyń, piwa, rozrywek oraz gdzie mogą zaspokoić swoje potrzeby duchowe."
        }
    }
    message_soldiers_and_forts {
        id: 245
        type: 2
        message_type: 4
        size [40, 30]
        title {
            text: "Wojsko i forty",
        }
        content {
            text: "By zorganizować oddziały zbuduj fort i centrum rekrutacji, który będzie wysyłał rekrutów pojedynczo do fortu, aż do jego zapełnienia. Są dwa typy fortów: piechoty i łuczników. W każdym forcie mieści się 16-tu żołnierzy, którzy tworzą kompanię. Jeśli żołnierz polegnie w walce zadaniem rekrutującego jest powołanie nowego rekruta.    @G57 @L@LBroń  @PŁucznicy sami zapewniają sobie łuki i strzały, ale oddziały piechoty muszą być wyposażone we włócznie okute miedzią. Po dostawie miedzi kowal wykuje odpowiednie włócznie, które następnie dostarcza się do centrum rekrutacji, aby zaopatrzyć w nie każdego nowego żołnierza. @L@LCele i instrukcje @POd teraz, cele misji nie będą się pojawiały na górze ekranu. Kliknij na symbol Ankh'u, na panelu kontrolnym, żeby przeczytać cele misji, a następnie odwiedź ministrów, by wyznaczyć drogę działania."
        }
    }
    message_trade_on_the_water {
        id: 246,
        type: 2,
        message_type: 4,
        size [40, 30]
        title {
            text: "Nad Brzegiem rzeki",

        }
        content {
            text: "Handel drogą wodną  @LHandlować można zarówno na rzece, jak i na morzu, jeśli do miasta prowadzą odpowiednie drogi wodne. Aby otworzyć drogę wodna odwiedź mapę świata. By handel drogą wodną był możliwy miasto potrzebuje portu.  @L@LŁowienie ryb na Nilu  @LNil jest bogatym źródłem ryb, które są miejscowym specjałem. Dieta złożona z różnorodnych składników zapewnia zdrowie i zadowolenie ludności. Żeby dostarczać tej różnorodności potrzebujesz łodzi rybackich.   @L@LBudowanie statków i łodzi  @LStocznia buduje okręty wojenne i łodzie rybackie. Każda łódź musi mieć swoje własne nabrzeże. Stocznia buduje statki na zamówienie nabrzeży. Tam gdzie nie ma nabrzeża, stocznia nie buduje statku.  @LMimo że pojedyncza stocznia może zaopatrzyć miasto we wszystko czego potrzebujesz, grupa stoczni umożliwi Ci znacznie szybsze uzupełnianie okrętów. Stocznia nie potrzebuje żadnych materiałów do produkcji łodzi rybackich, ale będzie potrzebować drewna do produkcji okrętów wojennych i transportowców.  @LOkręty wojenne, statki handlowe i łodzie rybackie mają głęboko kil i szerokie pokłady, aby móc żeglować po Nilu i wodach przybrzeżnych. Nie mogą one pływać ani po wąskich kanałach, ani po potokach, ani małych zatokach. Możesz budować stocznie, doki i przystanie wzdłuż uprzednio wymienionych, ale statki nie będą tam pływać.  @LPrzeszukaj linię brzegowa, aby odkryć odpowiednie marynistyczne tereny. Miej na uwadze, że wszystkie statki musza mieć swobodną 'drogę' do celu, dlatego nie buduj nabrzeża na jeziorze wewnątrz lądu ponieważ nawet jeśli to jezioro jest połączone z Nilem statki nie przepłyną potoku, który prowadzi do Nilu."
        }
    }
    message_at_the_waters_edge {
        id: 247,
        type: 2,
        message_type: 4,
        size [40, 30]
        title {
            text: "Nad morzem",

        }
        content {
            text: "Handel drogą wodną @LHandlować można zarówno na rzece, jak i na morzu, jeśli do miasta prowadzą odpowiednie drogi wodne. Aby otworzyć drogę wodna odwiedź mapę świata. By handel drogą wodną był możliwy miasto potrzebuje doku. @L@LŁowienie ryb na Nilu @LNil jest bogatym źródłem ryb, które są miejscowym specjałem. Dieta złożona z różnorodnych składników zapewnia zdrowie i zadowolenie ludności. Żeby dostarczać tej różnorodności potrzebujesz łodzi rybackich.   @L@LBudowanie statków i łodzi  @LStocznia buduje okręty wojenne i łodzie rybackie. Każda łódź musi mieć swoje własne nabrzeże. Stocznia buduje statki na zamówienie nabrzeży. Tam gdzie nie ma nabrzeża, stocznia nie buduje statku.  @LMimo że pojedyncza stocznia może zaopatrzyć miasto we wszystko czego potrzebujesz, grupa stoczni umożliwi Ci znacznie szybsze uzupełnianie okrętów. Stocznia nie potrzebuje żadnych materiałów do produkcji łodzi rybackich, ale będzie potrzebować drewna do produkcji okrętów wojennych i transportowców.  @LOkręty wojenne, statki handlowe i łodzie rybackie mają głęboko kil i szerokie pokłady, aby móc żeglować po Nilu i wodach przybrzeżnych. Nie mogą one pływać ani po wąskich kanałach, ani po potokach, ani małych zatokach. Możesz budować stocznie, doki i przystanie wzdłuż uprzednio wymienionych, ale statki nie będą tam pływać.  @LPrzeszukaj linię brzegowa, aby odkryć odpowiednie marynistyczne tereny. Miej na uwadze, że wszystkie statki musza mieć swobodną 'drogę' do celu, dlatego nie buduj nabrzeża na jeziorze wewnątrz lądu ponieważ nawet jeśli to jezioro jest połączone z Nilem statki nie przepłyną potoku, który prowadzi do Nilu.  @L@LProdukcja cegieł @LCegły są nieco tańszy materiałem budowlanym, który używa się do budowania niektórych grobowców. Do produkcji cegieł będziesz potrzebować cegielni oraz zapasów gliny i słomy."
        }
    }
    message_the_finer_things_tutorial {
        id: 248,
        type: 2,
        message_type: 4,
        size [40, 30]
        title {
            text: "Przedmioty zbytku",

        }
        content {
            text: "Kompleksy świątyń @LRośnie oddanie Egipcjan dla bogów-patronów. Domagają się oni większych miejsc do modlitwy. Większość miast chce wznieść kompleks świątyń wybranego boga, żeby w pełni uczestniczyć w zsyłanych dobrodziejstwach. Taką świątynię można powiększyć o wyrocznię i ołtarz poświecone mniej silnym bóstwom, które też przynoszą miastu korzyści. @L@LTowary luksusowe  @LPrócz lokalnie produkowanej biżuterii Egipcjanie cenią sobie także produkty importowane. By stać się prawdziwie cywilizowanym, miasto powinno mieć dostęp do różnorodnych towarów luksusowych.  @L@LZbiory drewna  @G58 @LW suchym Egipcie drewno jest rzadkim i cennym towarem. Regiony zalesione sa rzadkie. Aby zebrać to, co się do tego nadaje wysyła się drwali, którzy rąbią drzewa. Drewna używa się do budowy okrętów wojennych, transportowych oraz do wznoszenia budowli."
        }
    }
    message_housing_and_roads {
        id: 249,
        type: 2,
        message_type: 4,
        size [40, 30]
        title { text: "Domy i drogi" }
        content { text: "@PW pierwszej kolejności wieś będzie potrzebowała domów, w których zamieszkają osadnicy oraz sieci dróg, które umożliwią im łatwe i efektywne poruszanie się. @PZbuduj domy, a ludzie wkrótce wprowadzą się do wioski. @G50 @L@LDrogi  @L@PKliknij i pociągnij myszkę, aby jednorazowo wybudować dłuższą drogę. @G51 @PNa każdym skrzyżowaniu piesi musza wybrać dalszą drogę, tracisz więc nad nimi kontrolę. @G52 @PDokładnie planuj swoje drogi, buduj jak najmniej skrzyżowań, aby ludzie poruszali się według Twojej woli.  @PDroga, którą imigranci przyszli do miasta nazywa się 'Traktem królewskim'. Imigranci potrzebują swobodnego przejścia z tej drogi do terenów zabudowanych. Jeśli odseparujesz jakieś osiedla od tego ważnego łącznika ze światem wybudowane tam domy znikną.  @L@LAby opuścić jakikolwiek panel informacyjny, tzn. taki jak ten, kliknij prawym przyciskiem myszy." }
    }
    message_basic_healthcare {
        id: 250
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Podstawowa opieka zdrowotna" }
        content { text: "Musisz założyć, że przy rosnącej ilości mieszkańców miasto dotkną problemy zdrowotne. Malaria i choroby zakaźne są najczęściej spotykane. Uwaga! W wyniku wyjątkowo kiepskiej opieki zdrowotnej domostwa może dotknąć zaraza.  @PDom w którym wszyscy domownicy umrą na malarię lub chorobę zakaźną przez jakiś czas nie może być na nowo zasiedlony. @G64 @LMalaria @L@PMalaria dominuje na terenach błotnistych i blisko wód. Napis 'Uwaga Malaria' wskazuje, których domów mieszkańcy sa narażeni na śmierć od tej choroby.  @PDostęp do czystej wody z zapasów i środków owadobójczych z miejscowej apteki zmniejsza w każdym domostwie ryzyko zachorowań na malarię. Jak większość budynków, apteka funkcjonuje tylko wtedy, gdy zapewnisz pracowników i dostęp do drogi. @G63 @LChoroba @L@PMedycy pomagają zmniejszyć ryzyko wystąpienia choroby podając lekarstwa w domostwach, którymi się opiekują. Stałe dostawy żywności sa także ważne w zapobieganiu chorobom. Nakładka 'Zaraza' wskazuje domy, które są zagrożone śmiercią w następstwie choroby." }
    }
    message_requests_from_other_cities {
        id: 251
        type: 2
        message_type: 4
        size [40, 30]
        title {
            text: "Prośba z innego miasta"
            pos [0, 20]
        }
        content {
            text: "Jedno z zaprzyjaźnionych miast ma kłopoty i zwróciło się do Ciebie z prośbą. Jeśli chcesz pozostać w dobrych stosunkach z innymi miastami rozrastającego się królestwa zareaguj szubko i okaż dobrą wolę. @G65   @PJeśli masz w zapasach wystarczająco dużo potrzebnego im produktu naradź się z doradcą politycznym jak dostarczyć ten produkt potrzebującym."
        }
    }
    message_fire_in_the_village {
        id: 252,
        type: 2,
        message_type: 4,
        size [40, 30]
        title { text: "Pożar we wsi!" }
        content { text: "We wsi wybuchł pożar @L@PAby tego w przyszłości uniknąć, zbuduj remizę strażacką.   @PJak większości budynków publicznych, zapewnij jej pracowników by mogła funkcjonować. Aby znaleźć strażaków, wyślij kogoś w poszukiwaniu zamieszkałych domów. Jeśli zlokalizujesz mieszkańców otwiera się dostęp do pracowników, ale możesz mieć kłopoty z zapełnieniem wszystkich wakatów. Po tym jak zatrudnisz komplet, możesz wysłać patrole do wsi.  @PStrażacy sprawdzają, czy budynkom na ich trasach nie zagraża pożar. Mogą interweniować w każdym domu na odległości dwóch odcinków drogi.  @PKiedy strażak zobaczy pożar, gasi go wiadrami wody, a następnie wraca na swoją trasę patrolu. @G67 @PKliknij na 'niebezpieczeństwa' (Nakładka: Zagrożenie), żeby zobaczyć którym domom zagraża pożar. Jeśli budynek się spali możesz kliknąć na zgliszcza prawym przyciskiem myszy, żeby zobaczyć czym była budowla przed pożarem.  @L@LWiadomości  @L@PJeśli usłyszysz rozlegający się dzwonek razem z tym panelem, to znaczy że dostałeś wiadomość. Żeby ją przeczytać, kliknij lewym klawiszem na przycisk wiadomości. @L@PNiektóre ważne wiadomości (jak na przykład ta), pojawia się od razu na ekranie. Mniej ważne od razu idą do skrzyni z wiadomościami, więc upewniaj się co jakiś czas, że wszystkie przeczytałeś. Instrukcje specjalne (tak jak ta) są oznaczone kolorem niebieskim, dzięki czemu możesz do nich wrócić kiedy zechcesz." }
    }
    message_tutorial_collapsed_building {
        id: 253,
        type: 2,
        message_type: 4,
        size [40, 30]
        title { text: "Zawalenie się budynku" }
        content { text: "Niektóre duże budowle mogą się zawalić jeśli nie będą odpowiednio konserwowane. Żeby temu zapobiec wybuduj posterunek architektów. Podobnie jak w remizie musisz zatrudnić pracowników, w tym przypadku architektów, którzy będą patrolować ulice i remontować walące się budynki. @G68 @L@PKliknij na 'Zagrożenia' żeby przekonać się którym budynkom zagraża zawalenie lub pożar" }
    }
    message_tutorial_education {
        id: 254
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Edukacja", pos [0, 15] }
        content {
            text: "Teraz, gdy jako tako rozbudowałeś miasto, nadszedł czas, by umożliwić obywatelom edukację.  @L@PSzkoły i biblioteki nie mogą kształcić bez papirusu. @G69 @PZbieracze trzciny zaopatrują wytwórców papirusu, który następnie jest bezpośrednio dostarczany do instytucji edukacyjnych."
        }
    }
    message_tutorial_clean_water {
        id: 255
        type: 2
        message_type: 4
        size [40, 30]
        title {
            text: "Czysta woda",

        }
        content {
            text: "Gratulacje! Udało ci się zaopatrzyć spichlerz tej wioski w żywność. Teraz musisz umożliwić mieszkańcom dostęp do czystej wody pitnej ze specjalnych zapasów. Czysta woda jest lepsza niż woda ze studni.  @L@LŹródła wody  @L@PTak jak studnie, źródła wody musza być wybudowane na terenie z wodami powierzchniowymi, który jest oznaczony zielona trawą. Nie zapomnij zatrudnić okolicznych mieszkańców do ich obsługi. @G70   @L@PKiedy źródło wody zacznie funkcjonować nosiwodowie będą wysyłani do pobliskich domostw z wiadrami czystej wody. Kliknij na Nakładkę 'Woda' żeby zobaczyć które domy mają dostęp do czystej wody, które tylko do studziennej, a które w ogóle nie mają do niej dostępu.  @L@LMisja w skrócie, cele misji  @PAby przeprowadzić tę misję musisz 6 'szałasów' zaopatrzyć w żywność z bazaru. Mają one stać się 'skromnymi chałupami' zdatnymi do zamieszkania. Kliknij na ikonę 'przewiń' żeby przejrzeć cele tej misji."
        }
    }

    message_tutorial_municipal_structures {
    id: 256,
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Struktury miejskie" }
        content {
            text: "Dobra robota! Uruchomiłeś przemysł i możesz pomyśleć o wprowadzeniu kilku udoskonaleń w twoim mieście. Niektóre dzielnice wymagają upiększeń - staną się przez to atrakcyjniejsze, a niektóre publiczne budynki umożliwią twemu miastu sprawniejsze funkcjonowanie. @L@LOgrody, Pomniki i Place @G72 @POgrody, pomniki i place przekształcają przestrzeń wokół domów. Można zgrupować kilka ogrodów tak, aby stworzyły kompleks parkowy.  Umieść place przy drogach brukowanych aby podnieść ich estetykę i wpłynąć na atrakcyjność pobliskich ziem. @L@LBlokady drogi @G62 @PBlokady drogi mogą posłużyć do prowadzenia pieszych. Niektórzy ludzie mają określony cel swoich wędrówek, niektórzy nie. Błądzą po ulicach, zsyłając łaskę na mijane budynki. Blokady uniemożliwiają im przejście, przepuszczając tych, którzy mają cel i pozwalając im na dokończenie swoich spraw.  @L@LPrzeprawy wodne @G71 @PPromy umożliwiają miastu sprawniejsze funkcjonowanie. Starannie porozmieszczane przejścia wodne pozwalają mieszkańcom dostać się do niedostępnych w inny sposób rejonów, gdzie mogą upolować zwierzynę i znaleźć inne bogactwa. W pewnych wypadkach mogą one skrócić drogę niektórym kurierom pozwalając im w ten sposób oszczędzić czas."
        }
    }
    message_tutorial_monuments_and_more {
        id: 257
        type: 2
        message_type: 4
        size [40, 30]
        title {
            text: "Pomniki i inne budowle!"
        }
        content {
            text: "Ponieważ udało ci się zajść tak daleko w demie, nadszedł czas abyś zakosztował odrobinę tego, co Faraon ma do zaoferowania. Zasięgnij koniecznie kolejnych informacji od swoich nowych ministrów i skorzystaj z ich pomocy przy kierowaniu twoim rozrastającym się miastem. @L@LMonumenty @L@PMożesz zacząć budować swoją mastabę (grobowiec). Aby ją postawić, kliknij na przycisk 'Budowle religijne: pomniki'. Do stworzenia tego monumentalnego dzieła będzie ci potrzebna dostawa cegieł oraz murarze i wieśniacy (dostarczani przez obozy pracy). Na budowę masz tylko 11 lat! @G75 @L@LInne ułatwienia przy domostwie. @L@PW dodatku do wyrobów garncarskich, domostwa egipskie wymagają dostaw piwa i płótna (a także innych rzeczy niedostępnych w demie). Piwo jest wytwarzane w browarze z jęczmienia uprawianego na miejscowych farmach. Płótno jest przez tkaczy wyrabiane z lnu, kolejnej miejscowej uprawy. Podobnie jak jedzenie i wyroby garncarskie, piwo oraz płótno są rozprowadzane do domów z bazaru.  @L@LPrawo i porządek. @L@PSędzia sprawujący swój urząd w sądzie pomaga zmniejszyć ryzyko przestępstw poprzez wysłuchiwanie skarg i upewnianie się, że dominuje nastrój pokojowy. @L@LZdrowie i higiena  @L@PKażde miasto potrzebuje kilku balsamujących zwłoki do zapewnienia właściwych warunków sanitarnych, a także aby bardziej wyrafinowani mieszkańcy mogli pielęgnować zwyczaje pogrzebowe. Kostnica używa płótna (wyprodukowanego przez tkaczy) i świadczy usługi balsamiarskie w domach w przylegającym obszarze. Dentyści oferują w domach swoje wielce pożądane usługi. @L@LEdukacja. @L@PSzkoły i biblioteki nie mogą kształcić ludzi jeżeli zabraknie papirusu. Zbieracze trzciny dostarczają rzemieślnikom wyrabiającym papirus odpowiednich surowców, a następnie jest on rozprowadzany bezpośrednio do instytucji edukacyjnych. @G69 @L@LOkręty wojenne.  @L@PMoże się okazać, że do obrony swoich wybrzeży będziesz potrzebować ciężkich okrętów wojennych. Będziesz potrzebował drwala, który dostarczy drewno do cieśli okrętowego.  @L@LPodatki @L@PMimo że nie możesz osiągnąć dochodów poprzez handel, spróbuj ściągnąć należności od swojego ludu za pomocą podatków. Utwórz poborców podatkowych na terenie całego miasta, a zwłaszcza w najbardziej luksusowych dzielnicach."
        }
    }
    message_tutorial_the_gods_of_egypt {
        id: 258
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Bogowie Egiptu" }
        content {
            text: "Miasto Egipskie nie może kwitnąć bez odpowiednich miejsc kultu, takich jak świątynie i kaplice. Powinny być one usytuowane w pobliżu domów, którym służą i poświęcone jednemu z pięciu bogów: @L@POzyrysowi - bogu Nilu @PRa - bogu Królestwa @PPtahowi - bogu Rzemiosła @PSethowi - bogu Zniszczenia @PBastet - bogini Ogniska Domowego @L@PKażde miasto ma inne inklinacje religijne. W danym mieście tylko jeden bóg cieszy się szczególnie dużym poważaniem, natomiast inne bóstwa są czczone jako pomniejsze (niektóre z nich mogą być zupełnie nieznane). Patronką Thinisu jest Bastet.  @PZarówno główne jak i pomniejsze bóstwa mogą stać się nieprzyjazne, jeśli nie okaże im się należnej czci. Aby ułaskawić bogów, wybuduj wystarczająco dużo świątyń i kaplic poświęconych każdemu z nich. @PŚwiątynia wysyła do pobliskich mieszkańców kapłana, gwarantując w ten sposób powszechny dostęp do sprawowania kultu swojego boga. @G73 @LFestiwale @LFestiwale są kolejnym sposobem na ułagodzenie bogów. Zbuduj w mieście plac festiwalowy i rozkaż ministrowi wierzeń urządzenie festiwalu ku czci jednego z bogów. @L@LMinister wierzeń @L@PSkonsultuj się z ministrem wierzeń w sprawie określenia statusu każdego z bóstw w danym mieście oraz tego, czy bogowie są zadowoleni. Błyskawice są oznaką, że bóg gniewa się na Twoje miasto, natomiast błękitny, mistyczny znak dowodzi, że jest dla Twojego miasta łaskawy. Im częściej pojawiają oba znaki, tym  większe jest prawdopodobieństwo, że miasto odczuje obecność bogów (na dobre lub na złe) @PKliknij 'Nakładkę: Religia', aby zobaczyć, które z domów w mieście mają dostęp do świątyń."
        }
    }
    message_tutorial_industry {
        id: 259
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Przemysł" }
        content { text: "Po dostarczeniu ludziom podstawowego pożywienia i wody możesz wzbogacić ich życie dodatkowymi dobrami, takimi jak wyroby garncarskie.  @L@LPrzemysł i wyroby garncarskie.  @L@POtwórz w pobliżu wody gliniankę i umieść obok niej garncarza. Jeśli ma dostęp do siły roboczej, wkrótce wóz dowiezie glinę do garncarza, który zacznie wytwarzać wyroby ceramiczne dla miasta.  @PWybuduj skład do przechowywania gotowych produktów, a także dla nadmiaru gliny, którego garncarz już nie potrzebuje. Jeden punkt wydobycia gliny wystarczy dla dwóch garncarzy. @PPracownicy bazaru będą odbierać gotowe wyroby ze składu i rozprowadzać je, podobnie jak to robią z jedzeniem. @G47 @PManufaktury takie jak wytwórnie wyrobów garncarskich dostarczają także miejsc pracy dla mieszkańców miasta. Możesz teraz zwrócić się do ministra zatrudnienia o pomoc w odpowiednim rozmieszczeniu siły roboczej." }
    }
    message_tutorial_trade_with_other_cities {
        id: 260
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Handel z innymi miastami" }
        content { text: "Po tym jak udało Ci się wykształcić część ludzi możesz wytworzyć dodatkowy dochód poprzez sprzedawanie nadprodukcji papirusu sąsiednim miastom. Będziesz także musiał importować cegły z Perwadjyt, aby zbudować święty grobowiec. Kiedy będziesz gotowy kliknij na ikonę mapy świata, [tu obrazek] aby poznać inne miasta znane w świecie i rozpocznij handel" }
    }

    message_tutorial_flooded_clay_pit {
        id: 271
        type: 2
        message_type: 1
        
        size [30, 20]
        title { text: "Glinianka zatopiona" }
        content { text: "Jedna z naszych glinianek uległa zatopieniu. Musieliśmy ją zniszczyć po to, żeby nie stanowiła zagrożenia." }
    }
    
    message_kingdom_road_blocked {
        id: 279
        type: 2
        message_type: 1
        
        size [30, 20]
        title { text: "Trakt królewski zablokowany" }
        content { text: "Ostanie budowy zablokowały drogę prowadzącą przez te ziemie. Królewscy architekci otworzyli ponownie tę niezwykle ważną trasę nie pobierając za to opłaty. Niestety kilka budowli będzie musiało zostać przebudowanych." }
    }
    
    message_wrath_of_ra {
        id: 280
        type: 2
        message_type: 0
        
        size [30, 20]
        title { text: "Gniew Ra" }
        video { text: "@23" }
        content { text: "Ra karze Twoją arogancję poprzez podważenie Twojej reputacji w Królestwie. Tak jak Ty obraziłeś boga, tak Egipcjanie będą poniżać Ciebie." }
    }

    message_wrath_of_seth {
        id: 281
        type: 2
        message_type: 0
        
        size [30, 20]
        title { text: "Gniew Setha" }
        video { text: "@21" }
        content { text: "Zniewaga jaką wyrządziłeś Sethowi, skłania bóstwo do zniszczenia wszystkich Twoich statków!" }
    }

    message_wrath_of_seth_2 {
        id: 281
        type: 2
        message_type: 0
        
        size [30, 20]
        title { text: "Gniew Setha" }
        video { text: "@21" }
        content { text: "Zniewaga jaką wyrządziłeś Sethowi, skłania bóstwo do zniszczenia wszystkich Twoich statków!" }
    }

    message_the_world_map {
        id: 282
        type: 2
        message_type: 4
        size [40, 30]
        title {
            text: "Mapa świata",

        }
        content {
            text: "Twoje miasto, podobnie jak inne, jest umieszczone na mapie świata. Tu możesz zapłacić za otwarcie szlaku handlowego z miastem, które jest gotowe z Tobą handlować. @L@LInne miasta  @LMiasta, które wyrażają chęć handlowania z Tobą, są zaznaczone na mapie pełnym kolorem. Miasta, które sobie tego nie życzą, są zaznaczone kolorem przytłumionym. Aby zapoczątkować otwarcie szlaku, kliknij na miasto, z którym chcesz współpracować.  @L@LImport i eksport @LPo ustaleniu szlaku handlowego, musisz poinstruować ministra handlu, jakie zasoby i towary chcesz importować bądź eksportować. Nie możesz tego samego towaru jednocześnie importować i eksportować."
        }
    }

    message_tutorial_monuments {
        id: 283
        type: 2
        message_type: 4
        size [40, 30]
        title { text: "Monumenty" }
        content {
            text: "Po dostawie cegieł jesteś gotowy do rozpoczęcia prac nad grobowcem. Większość budowli wymaga zarówno wykwalifikowanych jak i niewykwalifikowanych robotników.   @L@LCechy budowlane  @LCechy budowlane dostarczają wykwalifikowanej siły roboczej do wznoszenia budowli. Grobowiec zbudowany jest w całości z cegieł i do jego wzniesienia potrzebna jest jedynie gildia murarska. Możesz postawić tyle gildii murarskich, na ile cię stać, ale sprawdź, czy masz wystarczającą ilość cegieł, aby zapewnić im ciągłe zatrudnienie.  @PKiedy gildia murarzy będzie dysponowała odpowiednią siłą roboczą, wyśle murarzy na miejsce wznoszenia budowli, gdzie będą oni czekać na cegły dostarczane przez niewykwalifikowanych robotników z obozów pracy. @L@LSiła robocza.  @LW czasie, gdy murarze oczekują na dostawę cegieł, grupy chłopów zaczynają im zwozić ogromne ilości tego materiału. Ponieważ ci sami chłopi muszą doglądać pól na równinie zalewanej przez Nil, możesz się spodziewać, że tempo pracy spadnie w momencie, gdy wody wycofają się i chłopi wrócą do pracy na roli. Możesz wybudować dodatkowe obozy pracy, tak aby robotnicy niepotrzebni przy pracy na polu mogli pracować przy grobowcu przez cały rok. @G75 @L@LKliknij na ikonę 'struktur religijnych', a następnie poszukaj miejsca, gdzie można zlokalizować tę ogromną budowlę."
        }
    }
    
    message_the_finer_things {
        id: 284
        type: 2
        message_type: 4
        size [40, 30]
        title {
            text: "Przedmioty zbytku"
        }
        content {
            text: "Kompleksy świątyń @LW miarę jak rośnie oddanie swemu patronowi, Egipcjanie zaczynają się domagać coraz większych miejsc kultu. Większość obywateli życzy sobie wzniesienia kompleksu świątyń dla wybranego bóstwa, tak aby mogli w pełni korzystać z jego albo jej łask. Gdy kompleks świątyń jest gotowy, można go rozbudowywać poprzez dodanie Wyroczni i ołtarza, z których każde jest poświecone innym, pomniejszym bóstwom. Bóstwa te także będą zsyłać na miasto pewne dobrodziejstwa.   @L@LKlejnoty @LZłotnicy, po otrzymaniu kamieni szlachetnych, mogą wytwarzać biżuterię. @PBiżuteria jest towarem luksusowym, na który istnieje popyt wśród wyższych warstw społecznych.  @L@LTowary luksusowe  @LOprócz wytwarzanej na miejscu biżuterii, Egipcjanie cenią także inne luksusowe dobra, które są dostępne jedynie poprzez import. Miasto potrzebuje dostępu do więcej niż jednego luksusowego towaru, aby można je było uznać za prawdziwie cywilizowane.  @L@LWydobywanie kamienia @LAby wydobywać kamień, bardzo poszukiwany materiał budowlany, zbuduj kamieniołom w pobliżu skalnej odkrywki. Pracownicy kamieniołomu będą dostarczali po jednym bloku kamiennym do miejsca składowania. Zatrudnij architektów, aby mieć pewność, że kamieniołomy się nie zapadną."
        }
    }

    message_innovations {
        id: 285
        type: 2
        message_type: 4
        size [40, 30]
        title {
            text: "Innowacje"
        }        
        content {
            text: "Uprawy łąkowe @LNiektóre ziemie są wystarczająco żyzne aby je uprawiać, mimo że nie znajdują się na terenach zalewowych. Możesz rozpoznać te obszary po porastających je wysokich, żółtych roślinach. Niektóre znajdujące się tam farmy są w stanie dać więcej niż jeden zbiór w ciągu roku, chociaż ich wydajność jest nieco niższa od wydajności farm z Dolinie Nilu. @G59   @L@LNawadnianie.  @LZastosuj nawadnianie aby zwiększyć żyzność ziem. Kanały irygacyjne w dolinie Nilu mogą być połączone bezpośrednio z Nilem, ale potrzebne będzie urządzenie do wynoszenia wody na suche obszary.   @L@LUrządzenia do czerpania wody  @LŻurawie wodne mogą być zbudowane na skraju terenów wylewowych lub na brzegu rzeki skąd można bezpośrednio czerpać wodę i dostarczać ją na suchą ziemię. Połącz urządzenie czerpiące wodę z kanałem irygacyjnym, aby dostarczyć wodę do farm w głębi lądu.  @L@LBudowniczy i cieśle  @LDo wzniesienia piramidy schodkowej będą potrzebne dwa nowe typy gildii budowlanych: budowniczych i cieśli. Budowniczowie czekają na placu budowy na kamienne bloki dostarczane przez chłopów. Tragarze wciągający bloki kamienne na wyższe poziomy budowli potrzebują ramp. Kiedy nadchodzi czas wzniesienia kolejnego poziomu, cieśla dostarcza z gildii drewno i konstruuje rampę dla tragarzy.  @L@LBalsamowanie zwłok. @LKażde miasto potrzebuje kilku specjalistów od balsamowania zwłoki do zapewnienia właściwych warunków sanitarnych, a także aby bardziej wyrafinowani mieszkańcy mogli pielęgnować tradycyjne zwyczaje pogrzebowe. Kostnica używa płótna (wyprodukowanego przez tkaczy) i świadczy usługi balsamowania zwłok w pobliskich domach."
        }
    }

    message_troops_return_failed {
        id: 287
        type: 2
        
        size [30, 20]
        title { text: "Kompania powraca" }
        content { text: "Pod osłoną nocy wraca z nieudanej misji nieszczęsna kompania, chroniąc się w wygodnych fortach miejskich." }
    }
    message_troops_return_victorious {
        id: 288
        type: 2
        
        size [30, 20]
        title {
            text: "Tryumf!!"
        }
        content {
            text: "Zwycięscy żołnierze maszerują dumnie do domu. Twoi ludzie pławią się w chwale zewsząd doświadczając życzliwości."
        }
    }
    message_city_retaken {
        id: 289,
        type: 2,
        
        size [30, 20]
        title { text: "Miasto odzyskane" }
    }
    message_osiris_is_upset {
        id: 290
        type: 2
        
        size [30, 20]
        title { text: "Ozyrys jest niezadowolony" }
        content { text: "Jeśli nie zrobisz czegoś aby go obłaskawić, pan wylewów Nilu ukarze miasto za brak pobożności, a przyszłoroczny wylew zniszczy wszystkie farmy." }
    }
    message_ra_is_upset_2 {
        id: 291
        type: 2
        
        size [30, 20]
        title { text: "Ra jest niezadowolony" }
        video { text: "@23" }
        content { text: "Zagniewany brakiem szacunku Ra osłabia Twą reputację w oczach ludu." }
    }
    message_ptah_is_upset {
        id: 292
        type: 2
        
        size [30, 20]
        title { text: "Ptah jest wściekły" }
        video { text: "@22" }
        content { text: "Zagniewany brakiem zainteresowania z Twojej strony Ptah niszczy jeden z magazynów." }
    }
    message_seth_is_upset {
        id: 293
        type: 2
        
        size [30, 20]
        title { text: "Seth jest wściekły" }
        video { text: "@21" }
        content { text: "Aby przypomnieć ci, że Seth chroni tylko tych, którzy okazują mu szacunek, bóg niszczy Twoją najlepszą kompanię żołnierzy i burzy jej fort." }
    }
    message_bast_is_upset {
        id: 294
        type: 2
        
        size [30, 20]
        title { text: "Bastet jest wściekła" }
        video { text: "@20" }
        content { text: "Bogini Bastet zraniona Twoją obojętnością zsyła zarazę, która dziesiątkuje miasto. Pamiętaj, że to od niej płynie zdrowie i szczęście." }
    }
    message_blessing_from_osiris {
        id: 295
        type: 2
        
        size [30, 20]
        title { text: "Łaska Ozyrysa" }
        video { text: "@24" }
        content { text: "Ozyrys, bóg wylewów, błogosławi miasto za jego szczere oddanie. Wszystkie farmy będą miały podwójny zbiór w stosunku do tego, jakiego oczekiwano w tym roku." }
    }
    message_construction_blessing {
        id: 1012
        type: 2

        size [30, 20]
        title { text: "Błogosławieństwo budowy" }
        content { text: "Bogowie cieszą się z twojego oddania i mocno wspierają budowę monumentu. Niech robotnicy odstąpią na bok, gdy spływa to błogosławieństwo." }
    }
    message_construction_blessing_minor {
        id: 1013
        type: 2

        size [30, 20]
        title { text: "Błogosławieństwo budowy" }
        content { text: "Bogowie dostrzegają twoją cześć i wspierają budowę monumentu. Niech robotnicy chwilę odpoczną, gdy nadchodzi ten dar." }
    }
    message_blessing_trade_from_ra {
        id: 296
        type: 2
        
        size [30, 20]
        title { text: "Łaska Ra" }
        video { text: "@23" }
        content { text: "Ra nagradza swoich wiernych. Przez następne dwa miesiące miasto może sprzedawać za granicę za podwójną cenę zwykłej wartości." }
    }
    message_blessing_trade_from_ptah {
        id: 297
        type: 2
        
        size [30, 20]
        title { text: "Łaska Ptaha" }
        video { text: "@22" }
        content { text: "Ptah wybiera jeden z magazynów o największej pojemności i dwukrotnie pomnaża ilość znajdujących się w nim kamieni szlachetnych, gliny, wyrobów garncarskich, lnu, płótna lub biżuterii." }
    }
    message_blessing_trade_from_seth {
        id: 298
        type: 2
        
        size [30, 20]
        title { text: "Łaska Setha" }
        video { text: "@21" }
        content { text: "Seth jest zadowolony z Twojej bojaźni i posłuszeństwa i dlatego zniszczy wrogów, którzy odważą się napaść na miasto." }
    }
    message_blessing_from_bast {
        id: 299,
        type: 2,
        
        size [30, 20]
        title { text: "Błogosławieństwo Bastet" }
        video { text: "@20" }
        content { text: "Ponieważ miasto jest tak wierne i oddane, Bastet błogosławi jego domostwom i bazarom obfitością jedzenia i wszelkich dóbr!" }
    }
    message_the_gods_are_wrathful {
        id: 300
        type: 2
        
        size [30, 20]
        title { text: "Bogowie są rozgniewani" }
        content { text: "Co najmniej jeden bóg jest zagniewany na miasto. Twoi ludzie błagają Cię, być wybudował więcej świątyń...i chętnie widzieliby także jakiś festiwal." }
    }
    message_illness {
        id: 301,
        type: 2,
        
        size [30, 20]
        title { text: "Choroba" }
        video { text: "smk\\sick.smk" }
    }
    message_disease {
        id: 302,
        type: 2,
        
        size [30, 20]
        title { text: "Zaraza" }
        video { text: "smk\\sick.smk" }
    }
    message_pestilence {
        id: 303,
        type: 2,
        
        size [30, 20]
        title { text: "Plaga" }
        video { text: "smk\\sick.smk" }
    }
    message_the_spirit_of_seth {
        id: 304,
        type: 2,
        
        size [30, 20]
        title {
            text: "Duch Setha",
        }
        video {
            text: "@21"
        }
        content {
            text: "Seth przypomina o swojej obietnicy chronienia Cię i z przyjemnością doprowadza do zagłady tych, którzy odważyli się zagrozić miastu."
        }
    }
    message_the_emperors_respect {
        id: 305,
        type: 2,
        
        size [30, 20]
        title {
            text: "Szacunek Władcy",
        }
    }
    message_the_emperors_respect_1 {
        id: 306,
        type: 2,
        
        size [30, 20]
        title { text: "Szacunek Władcy" }
    }
    message_the_emperors_respect_2 {
        id: 307,
        type: 2,
        
        size [30, 20]
        title { text: "Szacunek Władcy" }
    }
    message_working_hippodrome {
        id: 308,
        type: 2,
        
        size [30, 20]
        title { text: "Hipodrom" }
        video { text: "smk\\\\1st_chariot.smk" }
    }
    message_compliance_now_possible {
        id: 309,
        type: 2,
        message_type: 2,
        
        size [30, 20]
        title { text: "Możliwe wysłanie daru" }
        content { text: "Zarządca skarbu informuje, że miasto posiada wystarczającą liczbę debenów by wypełnić prośbę." }
    }
    message_tutorial_finances {
        id: 310,
        type: 2,
        message_type: 4
        size [40, 30]
        title { text: "Finanse" }
        content {
            text: "Podatki @LWielkie miasto, oprócz funduszu początkowego, potrzebuje dodatkowych dochodów. Jednym ze sposobów na ich zdobycie jest zbieranie podatków. Do ich ściągania potrzebny jest pałac oraz poborcy podatkowi. Nie zapomnij stworzyć odpowiedniej ilości biur poborców podatkowych, zwłaszcza w zamożnych dzielnicach. Pamiętaj, że im większy dobrobyt panuje w danym domostwie, tym większe podatki będą musieli płacić jego mieszkańcy. @L@LTwoja osobista pensja. @LPo wybudowaniu rezydencji możesz pobrać pensję ze skarbca miejskiego. Fundusze osobiste są pobierane przez Twoją rodzinę wtedy, kiedy wymaga tego sytuacja, nawet w późniejszych misjach. Strzeż się jednak przed pobieraniem wyższej pensji niż pozwala ci na to Twoja pozycja, gdyż może to mieć szkodliwy wpływ na Twój status w królestwie."
        }
    }
    message_mission_defeat {
        id: 311,
        type: 2,
        
        size [30, 20]
        title { text: "Porażka!" }
        content { text: "O dniu pełen goryczy! Było nie do pomyślenia, że tak marnie możesz skończyć. Zawiodłeś swoich ludzi, przodków i potomnych. Egipt pragnie, aby inny przywódca zajął Twoje miejsce..." }
    }
    message_mission_victory {
        id: 312,
        type: 2,
        
        size [30, 20]
        title { text: "Zwycięzca" }
        video { text: "smk\\win_game.smk" }
        content { text: "Unused entry 312" }
    }
    message_enemy_rome_army_attacks {
        id: 313
        type: 2
        message_type: 7
        
        size [30, 20]
        title { text: "Atak nieprzyjaciół" }
        video { text: "smk\\spy_army.smk" }
        content { text: "Wrogowie Rzymu stoją na skraju miasta. Możesz się spodziewać, że wpadną na jedną lub dwie czary wina, czy też cokolwiek innego, co im przyjdzie do głowy!" }
    }
    message_storage_yards_ready_to_fulfill_request {
        id: 314,
        type: 2,
        message_type: 2,
        
        size [30, 20]
        title {
            text: "Możliwe wysłanie darów",
        }
        content {
            text: "Minister finansów donosi, że magazyny miejskie mają teraz wystarczające zasoby, aby zaspokoić aktualne zapotrzebowanie."
        }
    }
    message_kingdom_road_obstructed {
        id: 315,
        type: 2,
        
        size [30, 20]
        title {
            text: "Trakt królewski zatarasowany",
        }
        content {
            text: "Architekci musieli zburzyć ostatnie budowle, aby zapewnić przejście do pozostałej części Egiptu."
        }
    }
    message_no_working_dock {
        id: 316,
        type: 2,
        
        size [30, 20]
        title { text: "Żaden dok nie pracuje" }
        content { text: "Mimo że zażądałeś od ministra handlu, aby rozpoczął handel z kupcami morskimi, ale ci ostatni nie mogą przybić do brzegu! Musisz zbudować doki i dostarczyć do nich pracowników. W momencie, gdy zaczną one funkcjonować, pojawią się statki i rozpocznie się handel." }
    }
    message_fishing_boats_cant_navigate {
        id: 317,
        type: 2,
        
        size [30, 20]
        title { text: "Łodzie rybackie nie żeglują" }
        content { text: "Rybacy donoszą, że most uniemożliwia im przepłynięcie, bo nie mieszczą się pod nim. Usuń go aby statki mogły przepływać z dostawą świeżych ryb." }
    }
    message_health {
        id: 318,
        type: 3,
        
        size [30, 20]
        title {
            text: "Zdrowie",
        }
        content {
            text: "Ludzie chcą być zdrowi. Jest to możliwe pod warunkiem, że będą regularnie badani przez lekarza. Jeśli choć raz podupadną na zdrowiu, istnieje ryzyko, że zachorują. @PChorym potrzebne są szpitale. Jeśli brakuje w nich miejsca, chorzy umrą.  @PZadaniem klinik jest zapobieganie chorobom, natomiast aptekarze je leczą.  @L@LOd czasu do czasu może wybuchnąć zaraza. Bastet znana jest z tego, że zsyła choroby na tych, którzy ją rozgniewali. W takiej sytuacji jedynym ratunkiem jest dobrze zorganizowana służba zdrowia. Minister zdrowia poinformuje Cię o stanie szpitali."
        }
    }
    message_messages_await_you {
        id: 319,
        type: 3,
        
        size [30, 20]
        title {
            text: "Czekają na Ciebie wiadomości",
        }
        content {
            text: "Fanfary oznaczają, że Twój pisarz otrzymał dla ciebie nową wiadomość i zachował ją wśród swoich dokumentów.  @L@LNiektóre wiadomości, tak jak na przykład ta, otwierają się automatycznie. Są to bardzo pilne wiadomości, które zdaniem pisarza powinieneś natychmiast przeczytać. Możesz je przeglądnąć później klikając na przycisk wiadomości.  @PWiadomości ważne, w odróżnieniu od pilnych, są sygnalizowane przez specjalne fanfary, ale nie pojawiają się automatycznie. Większość wiadomości to wiadomości zwykłe sygnalizowane przez zwykłe fanfary. Możesz je przejrzeć później w dogodnym momencie. @L@LWszystkie wiadomości są przechowywane przez Twojego pisarza, tak więc możesz do nich powrócić kiedy masz na to ochotę. Możesz je także usunąć. Jeśli potrzebne Ci są dodatkowe informacje, wybierz pomoc z paska menu i kliknij na 'wiadomości od Twojego pisarza' (przy końcu tabeli zawartości)."
        }
    }
    message_local_uprising {
        id: 320,
        message_type: 7
        
        size [30, 20]
        urgent: 1
        title { text: "Lokalne powstanie" }
        content { text: "Niektórzy mieszkańcy, zainspirowani przez Setha, zdecydowali się wyrazić głośno swoje żale, które od dawna do Ciebie żywią!!" }
    }
    message_small_blessing_from_osiris {
        id: 321
        type: 2
        
        size [30, 20]
        title { text: "Błogosławieństwo Ozyrysa" }
        video { text: "@24" }
        content { text: "Ozyrys docenił wierność i oddanie miasta. Wezbrane wody Nilu przy następnej powodzi naniosą mnóstwo żyznej gleby daleko w głąb doliny." }
    }
    message_minor_blessing_from_ra {
        id: 322
        type: 2
        
        size [30, 20]
        title { text: "Błogosławieństwo Ra" }
        video { text: "@23"}
        content { text: "Zachęcony okazywanym mu przez Ciebie szacunkiem Ra pozwala, abyś częściowo odzyskał Twoja reputację w Królestwie." }
    }
    message_minor_blessing_from_ptah {
        id: 323
        type: 2
        
        size [30, 20]
        title { text: "Błogosławieństwo Ptaha" }
        video { text: "@22" }
        content { text: "Ptah jest zadowolony z poświęcanej mu uwagi i sprawia, że cieśle okrętowi, tkacze oraz złotnicy w całym mieści są doskonale zaopatrzeni w surowce." }
    }
    message_minor_blessing_from_seth {
        id: 324
        type: 2
        
        title { text: "Błogosławieństwo Setha" }
        video { text: "@21" }
        content { text: "Aby wynagrodzić Twoje posłuszeństwo Seth obiecuje chronić Twoich żołnierzy na odległych polach walki." }
    }
    message_small_blessing_from_bast {
        id: 325
        type: 2
        
        size [30, 20]
        title { text: "Błogosławieństwo Bastet" }
        video { text: "@20" }
        content { text: "Bastet jest zadowolona z tego, że miasto oddaje jej cześć. Inicjuje festiwal, który sprawi, że wszyscy bogowie zwrócą uwagę na Twoją pobożność." }
    }
    message_disease_strikes {
        id: 326,
        type: 2,
        message_type: 1,
        
        size [30, 20]
        title {
            text: "Choroba uderza",
        }
        content {
            text: "Słaba opieka lekarska sprawiła, że choroba dotknęła jedno z domostw w mieście. Ludzie chorują i umierają, a Ty nie możesz im pomóc. Popraw warunki sanitarne niektórych okolic."
        }
    }
    message_a_plague {
        id: 327,
        type: 2,
        message_type: 1,
        
        size [30, 20]
        title {
            text: "Plaga",
        }
        content {
            text: "W mieście wybuchła zaraza. Obawialiśmy się, że to się wydarzy przy tak słabej @53opiece&zdrowotnej. Módl się, żeby aptekarze powstrzymali zarazę zanim się rozprzestrzeni!"
        }
    }
    message_malaria {
        id: 328,
        type: 2,
        message_type: 1,
        
        size [30, 20]
        title {
            text: "Malaria",
        }
        content {
            text: "W niektórych domach zapanowała malaria. Należy zastosować specjalne środki, aby uniknąć tego w przyszłości."
        }
    }
    message_blessing_reputation_from_ra {
        id: 329,
        type: 2,
        
        size [30, 20]
        title { text: "Łaska Ra" }
        video { text: "@23" }
        content {
            text: "Uczciłeś Ra, dlatego też znacznie poprawiła się Twoja reputacja w Królestwie!"
        }
    }
    message_minor_blessing_trading_from_ra {
        id: 331,
        type: 2,
        
        size [30, 20]
        title { text: "Błogosławieństwo Ra" }
        video { text: "@23" }
        content { text: "Aby nagrodzić Twoją pełną szacunku postawę, Ra natchnął Twoich partnerów handlowych do kupna większej ilości towarów niż początkowo zamierzali." }
    }
    message_wrath_of_ra_2 {
        id: 332,
        type: 2,
        
        size [30, 20]
        title { text: "Gniew Ra" }
        video { text: "@23" }
        content { text: "Wzbudziłeś gniew Ra! Bóg zmniejszył znaczenie miasta i kupcy nabędą mniej towarów niż poprzednio." }
    }
    message_wrath_of_ra_3 {
        id: 333,
        type: 2,
        
        size [30, 20]
        title { text: "Gniew Ra" }
        video { text: "@23" }
        content { text: "Tak jak Ty porzuciłeś Ra, tak Twoi partnerzy handlowi porzucą Ciebie. Ani statki, ani karawany nie odwiedzą miasta przez cały rok." }
    }
    message_ra_is_upset {
        id: 334,
        type: 2,
        
        size [30, 20]
        image { id: 224, pos [15, 15] }
        title { text: "Ra jest wściekły!" }
        video { text: "@23" }
        content { text: "Tak jak Ty odtrąciłeś Ra, tak Twoi partnerzy handlowi odtrącą bogów Twojego miasta. Postanowili kupować od Ciebie mniej niż przedtem." }
    }
    message_wrath_of_bast_2 {
        id: 335,
        type: 2,

        size [30, 20]
        title { text: "Gniew Bastet", }
        content { text: "Twoje miasto uniknęło gniewu Bastet – bogini chciała zrównać z ziemią twoje najokazalsze domy, lecz nie znalazła dziś żadnego godnego jej furii. Strzeż się jednak drażnienia Bogini Domu, bo jest cierpliwa i długo pamięta. Okaż Bastet należny jej szacunek, zanim powróci." }
    }
    message_wrath_of_ra_4 {
        id: 336,
        type: 2,
        
        size [30, 20]
        title {
            text: "Gniew Ra",
        }
        content {
            text: "Ra dopilnuje byś został ukarany za ten brak szacunku"
        }
    }
    message_wrath_of_osiris_3 {
        id: 337,
        type: 2,
        
        size [30, 20]
        title {
            text: "Gniew Ozyrysa",
        }
        video {
            text: "@24"
        }
        content {
            text: "Ozyrys jest rozwścieczony, jednakże nie może Cię ukarać. Ciesz się dopóki możesz, następnym razem Twoje miasto może nie mieć tyle szczęścia."
        }
    }
    message_blessing_inundation_from_osiris {
        id: 340,
        type: 2,
        
        size [30, 28]
        title { text: "Ozyrys Błogosławi Cię" }
        video { text: "@24" }
        content { text: "Ozyrys nagradza tych, którzy oddają mu cześć. Następnym razem wylew Nilu będzie znacznie lepszy, niż oczekiwaliśmy." }
    }
    message_wrath_of_osiris_4 {
        id: 341,
        type: 2,
        
        size [30, 20]
        title { text: "Gniew Ozyrysa" }
        video { text: "@24" }
        content { text: "Ozyrys przypomina Ci, że należy mu się szacunek. Następny wylew będzie o wiele mniejszy, niż oczekiwaliśmy." }
    }
    message_mediocre_inundation_seers {
        id: 342,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Nasi jasnowidze ostrzegają, że nadchodzący wylew będzie w najlepszym przypadku przeciętny." }
    }
    message_poor_inundation_seers {
        id: 343,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Kapłani spodziewają się w nadchodzącym roku marnego wylewu." }
    }
    message_no_inundation {
        id: 344,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Złe wieści! Wszystkie znaki wskazują na to, że w tym roku Nil nie wyleje!" }
    }
    message_poor_inundation {   
        id: 345,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Kapłani przepowiadają słaby wylew w przyszłym roku. Ludzie błagają Cię, abyś poświęcił więcej uwagi Ozyrysowi i modlił się o obfitsze wylewy w nadchodzących latach." }
    }
    message_mediocre_inundation {
        id: 346,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Spodziewamy się, że następny wylew będzie w najlepszym przypadku przeciętny. Okaż Ozyrysowi większy szacunek, a być może w nadchodzących latach wody Nilu skuteczniej użyźnią glebę." }
    }
    message_good_inundation {
        id: 347,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Wszystko zwiastuje na obfity wylew w przyszłym roku." }
    }
    message_excellent_inundation {
        id: 348,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Farmerzy cieszą się z zapowiedzi wyjątkowo obfitego wylewu w nadchodzącym roku!" }
    }
    message_perfect_inundation {
        id: 349,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title { text: "Notowania wody na Nilu" }
        content { text: "Na miasto spłynie błogosławieństwo wyjątkowo pomyślnego wylewu w przyszłym roku!" }
    }
    message_temple_complex_to_osiris {
        id: 350,
        
        size [30, 20]
        title {
            text: "Kompleks świątynny Ozyrysa",
        }
        subtitle {
            text: "Religia",
        }
        content {
            text: "Jeśli wybudujesz świątynię dla Ozyrysa, nagrodzi on miasto obfitym wylewem. Jest bardziej prawdopodobne, że wylewy będą obfite, jeśli w mieście znajdzie się kompleks świątyń poświęconych Ozyrysowi. Możesz dobudować do świątyni następujące elementy: @L@LOłtarz Sebeka, boga żyzności. @LSebek daje kapłanom Ozyrysa szczególną moc: kiedy przechodzą oni ulicami miasta, mieszkańcy domów które mijają nagle zadowalają się mniejszą ilością jedzenia i innych dóbr. @L@LWyrocznię Min, boga odrodzenia się przyrody. @LKiedy miasto uczci Min, pobłogosławi on miastu, przyśpieszając odrastanie trzcin i drzew, a także rozmnażanie zwierząt ofiarnych i powiększając łup z polowań i połowów. @L@LLudzie bardzo lubią mieszkać obok kompleksu świątyń. Jeśli chcesz dodatkowych informacji na temat religii, kliknij @51tutaj. @L@LMożesz dowiedzieć się czegoś na temat Ozyrsa, Sebeka i Mina w starożytnym Egipcie klikając @376tutaj."
        }
    }
    message_temple_complex_to_ra {
        id: 351,
        
        size [30, 20]
        title {
            text: "Kompleks świątynny Ra",
        }
        content {
            text: "Ra uśmiecha się do miasta, które poświęciło mu kompleks świątyń i nagradza je w taki sposób, że również wszyscy inni w Królestwie uśmiechają się do osady. Wybudowanie kompleksu świątyń zwiększa wskaźnik królestwa. W wypadku popadnięcia miasta w długi, pozwala Ci na spłacanie niższych odsetek. Wybudowanie ołtarza i wyroczni w kompleksie Ra, pomaga kierować sprawami miasta: @L@LOłtarz Ma'at, bogini sprawiedliwości. @LPoprzez kapłanów Ra, Ma'at zsyła na miasto spokój. Przechadzając się obok domów zmniejszają oni prawdopodobieństwo, że wyjdą z nich przestępcy. Samo istnienie ołtarza zmniejsza ogólne ryzyko wystąpienia przestępczości. @L@LWyrocznia Horusa, boga faraonów. @LWyrocznia zwiększa oddanie poddanych dla faraona i królestwa oraz sprawia, iż bez żalu zadowalają się niższymi zarobkami. Więcej informacji o religii uzyskasz klikając @51tutaj. @L@LLudzie uwielbiają mieszkać przy kompleksie świątynnym. Aby się dowiedzieć więcej na temat religii, kliknij @51tutaj. @L@LInformacje o Ra, Ma'at oraz Horusie w starożytnym Egipcie znajdziesz klikając @377tutaj."
        }
    }
    message_temple_complex_to_ptah {
        id: 352,
        
        size [30, 20]
        title {
            text: "Kompleks świątynny Ptaha",
        }
        content {
            text: "Kiedy wybudujesz mu kompleks świątynny, Ptah przyśpieszy produkcję wielu zakładów przemysłowych, łącznie z kopalniami złota, miedzi, kamieni szlachetnych, odkrywkami gliny, produkcją okrętów, złotnikami i tkaczami. Ołtarz i wyrocznia w kompleksie świątynnym poświęconym Ptahowi zwiększają produkcję innych zakładów a także umiejętności nauczycieli.  @L@LOłtarz Amona, boga Słońca. @LZadowolony z uwagi jaką mu poświęcasz, Amon sprawia, że kamieniołomy, drwale i wypalacze cegieł pracują wydajniej. @L@LWyrocznia Tota, boga mądrości i nauki.  @LCelem Tota jest niesienie światła wiedzy jak największej ilości ludzi. Kiedy wybudujesz mu świątynię, bibliotekarze i nauczyciele będą zużywali mniej papirusu do nauczania mieszkańców miasta. @L@LLudzie uwielbiają mieszkać w pobliżu kompleksu świątynnego. Aby dowiedzieć się więcej na temat religii, kliknij @51tutaj. @L@LInformacje o Ptahu, Amonie i Tocie w starożytnym Egipcie znajdziesz klikając @378tutaj."
        }        
    }
    message_temple_complex_to_seth {
        id: 353,
        
        size [30, 20]
        title { text: "Kompleks Świątynny Seta" }
        content { text: "Jeśli w mieście znajdzie się kompleks świątynny poświęcony Setowi, bóg natchnie duchem bojowym żołnierzy, dając im większe doświadczenie i chroniąc ich w walce. Dodatkowe budynki świątyni to:  @L@LOłtarz Anubisa, boga śmierci. @LAnubis daje mieszkańcom miasta łatwiejszy dostęp do życia wiecznego. Za sprawą jego błogosławieństwa, balsamującym zwłoki wystarczy mniejsza ilość lnu aby przygotować zmarłych do wieczności.   @L@LWyrocznia Sechmet, bogini wojny. @LSechmet obdarza kapłanów Setha mocą zmniejszania ryzyka wystąpienia przestępstw w mijanych przez nich domach oraz pozwala im ujmować przestępców.  @L@LLudzie chętnie mieszkają w sąsiedztwie kompleksu świątynnego. Więcej informacji na temat religii znajdziesz klikając @51tutaj. @L@Laby znaleźć informacje na temat Seta, Anubisa i Sechmet w starożytnym Egipcie klikając @379tutaj." }
    }
    message_temple_complex_to_bast {
        id: 354,
        
        size [30, 20]
        title { text: "Kompleks świątynny Bastet" }
        content { text: "Wybudowanie świątyni Bastet przynosi szczęście miastu. Bastet sprawia, że mieszkańcy miasta są szczęśliwi, gdyż są w stanie zadowolić się mniejszą ilością dóbr. Dzięki niej mieszkańcy konsumują wolniej, a rezultaty działalności artystów, nauczycieli i lekarzy trwają dłużej. Jej siostrzane boginie także wpływają na poprawę życia twoich poddanych: @L@LOłtarz Izydy, bogini uzdrawiania. @LPoprzez kapłanki Bastet, które przechodzą obok domów, Izyda kładzie swe uzdrawiające ręce na populacji miasta, usuwając zarazę z przechodniów i oczyszczając zainfekowane domostwa. Izyda dba o poprawienie ogólnego stanu zdrowia mieszkańców. @L@LWyrocznia Hathor, bogini radości, miłości i świętowania. @LHathor, której schlebiłeś wznosząc dla niej świątynię, poprawi nastrój twoich mieszkańców i wpłynie na ogólne samopoczucie.  @L@LLudzie chętnie mieszkają w sąsiedztwie świątyni. Więcej informacji na temat religii znajdziesz klikając @51tutaj. @L@LMożesz dowiedzieć się czegoś więcej o Hathor, Bastet oraz Izydzie w starożytnym Egipcie klikając @380tutaj." }
    }
    message_building_firehouse {
        id: 355,
        
        size [30, 20]
        title {
            text: "Remiza strażacka",
        }
        content {
            text: "Niektóre budynki w mieście narażone są na pożary. Są to przede wszystkim zaniedbane dzielnice i budynki przemysłowe, takie jak wytwórnie ceramiki. Jeśli nie zrobisz nic, aby powstrzymać ognia, może się on rozprzestrzenić i zniszczyć jednocześnie całe sekcje miasta. Aby temu zapobiec zbuduj jednostki straży pożarnej w pobliżu budynków narażonych na spłonięcie. Komendanci straży wędrują po mieście (kliknij @42tutaj aby dowiedzieć się więcej na temat wędrowców), redukując ryzyko powstawania pożarów w mijanych przez siebie budynkach @G67 @PW razie wybuchu pożaru, znajdujący się w pobliżu strażacy spieszą, aby go ugasić. Jeśli mają do przebycia daleka drogę, płomienie mogą się rozprzestrzenić i zniszczenie miasta może być bardzo poważne. @PNakładka @18Pożary to praktyczny przewodnik na temat ochrony przeciwpożarowej. Ukaże komendantów straży w trakcie pracy, a także co ważniejsze, wskaże budynki szczególnie narażone na pożar. Posłuż się tymi informacjami, aby zaplanować usytuowanie następnego budynku straży pożarnej. @PStraż potrzebuje dróg i odpowiedniej siły roboczej, aby sprawnie funkcjonować. Mieszkańcy nie są zachwyceni sąsiedztwem straży."
        }
    }
    message_building_warship_wharf {
        id: 356,
        
        size [30, 20]
        title {
            text: "Przystań okrętów wojennych",
        }
        content {
            text: "Okręty wojenne powstają na nabrzeżach. Zamówienia na nie płyną z nabrzeża do @82cieśli&okrętowego.  @PNabrzeża dla okrętów wojennych potrzebują zarówno dostępu do dróg jak i siły roboczej. Musza także znajdować się na prostym odcinku brzegu. Statki muszą mieć zapewnioną możliwość łatwego zawijania do brzegu. Mieszkańcy nie chcą mieszkać w pobliżu nabrzeży dla okrętów wojennych. Bądź co bądź, niektórzy marynarze nie mają najlepszej reputacji.  @PKiedy statek nie jest zaangażowany w bitwę na morzu, jego załoga woli przebywać przy nabrzeżu. Może tu odpocząć w oczekiwaniu na następną bitwę.  @PPrzeczytaj tekst na temat @365okrętów&wojennych, aby dowiedzieć się jak manewrować nimi w bitwie. @L@LTradycja militarna starożytnego Egiptu jest długa i barwna. Kliknij @184tutaj, aby dowiedzieć się więcej na ten temat."
        }
    }
    message_building_transport_wharf {
        id: 357,
        
        size [30, 20]
        title {
            text: "Przystań okrętów transportowych.",
        }
        content {
            text: "Okręty transportowe powstają na nabrzeżach transportowych. Pierwszą rzeczą, jaką zajmuje się nabrzeże jest złożenie zamówienia u cieśli okrętowego na @82statek&transportowy.  @PNabrzeża dla okrętów transportowych potrzebują zarówno dostępu do dróg jak i siły roboczej. Muszą także znajdować się na prostym odcinku brzegu. Statki muszą mieć zapewnioną możliwość łatwego zawijania do brzegu. Mieszkańcy nie chcą mieszkać w pobliżu nabrzeży dla statków transportowych.  @PPrzeczytaj tekst na temat @367okrętów&transportowych, aby dowiedzieć się jak nim manewrować. @L@LTradycja militarna starożytnego Egiptu jest długa i barwna. Kliknij @181tutaj, aby dowiedzieć się więcej na ten temat."
        }
    }
    message_building_roadblock {
        id: 358,
        
        size [30, 20]
        title {
            text: "Blokada drogi",
        }
        content {
            text: "Blokady drogowe pomagają kontrolować wybór drogi wędrowców i przechodniów. Kiedy znajdą się oni w pobliżu blokady, zawracają. Blokady nie wpływają jednak na zmianę celu wędrówki przez wędrowców mających do spełnienia określone zadanie.   @PWybuduj blokadę tam, gdzie wędrowcy nie muszą chodzić, na przykład w drodze do obszarów przemysłowych. Uważaj jednak, aby nie zamknąć całkowicie takich rejonów dla wędrowców. Ta sama blokada, która nie pozwala sprzedawcy z bazaru na przejście do sektora przemysłowego, zatrzyma także architektów, komendantów straży pożarnej i policjantów. Nie pozwala ona także werbującym do pracy na przemierzenie drogi z obszarów przemysłowych do dzielnic mieszkalnych, gdzie wyszukują pracowników. @G62 @PBlokady nie wymagają obsługi, należy tylko umieścić je na drogach. Nie mają wpływu na atrakcyjność danej dzielnicy dla mieszkańców."
        }
    }
    message_building_hunting_lodge {
        id: 359,
        
        size [30, 20]
        title {
            text: "Chata myśliwych",
        }
        content {
            text: "Wybuduj chatę myśliwych, z której będziesz wysyłał myśliwych na polowanie. Można polować na strusie, ptactwo i antylopy. @PDomy myśliwskie można budować wszędzie, choć rozsądnie jest umieścić je w pobliżu stad zwierząt. Domy te muszą mieć dostęp do dróg oraz zapewnioną siłę robocza. Kiedy będą gotowe, na ich podwórzu ujrzysz myśliwego ćwiczącego się w strzelaniu do tarczy.  @PMyśliwi przemieszczają się z domu myśliwskiego na obszary, gdzie znajdują się zwierzęta. Zdobycz jest przez nich zanoszona do domu myśliwskiego i tam przygotowuje się ją do spożycia. Załadowany mięsem wóz odjeżdża do @3spichlerza lub @4magazynów (jeśli uprzedzono je, że mają przyjąć ładunek). @G60 @PDziczyzna jest istotnym elementem diety mieszkańców miasta. Zapewnia różnorodność, za którą tęsknią. Niestety, nie można pokryć zapotrzebowania na mięso wyłącznie samą dziczyzną. Wielkość stad jest ograniczona, zatem polowanie nie dostarczy takiej ilości jedzenia jaka jest potrzebna dużemu miastu. Aby uzyskać dodatkowe informacje na temat żywienia mieszkańców, przeczytaj wprowadzenie na temat @45rolnictwa&i&produkcji&pożywienia. @PMięso (a także @89słoma) są też potrzebne w @479zoo jako pokarm dla zwierząt. @PDomy myśliwskie zmniejszają atrakcyjność danego obszaru dla mieszkańców.  @L@LDziczyzna służyła jako uzupełnienie diety w starożytnym Egipcie, zaś polowanie było ulubionym sportem elity. Kliknij @383tutaj, aby uzyskać więcej informacji."
        }
    }
    message_building_cattle_ranch {
        id: 360,
        
        size [30, 20]
        title {
            text: "Hodowla bydła",
        }
        content {
            text: "Hoduj bydło, aby dostarczyć mięso mieszkańcom miasta. @PRancza muszą być usytuowane w pobliżu dróg i muszą mieć do dyspozycji siłę roboczą. Potrzebna jest im także słoma, pochodząca z farm @89zboża lub importowana od @47partnerów&handlowych. Rancza nie muszą znajdować się na żyznych obszarach, ani nie potrzebują dostępu do wody. @PPrzeczytaj wprowadzenie na temat @45prowadzenia&farm i produkcji pożywienia aby dowiedzieć się jaką pozycje w diecie ludności zajmuje mięso.   @PRancza cuchną, dlatego też ludzie niechętnie osiedlają się w ich sąsiedztwie.  @L@LStarożytni Egipcjanie hodowali wiele zwierząt na pożywienie. Kliknij @186tutaj aby dowiedzieć się czegoś więcej."
        }
    }
    message_building_gemstone_mine {
        id: 361,
        
        size [30, 20]
        title {
            text: "Kopalnie kamieni szlachetnych",
        }
        content {
            text: "Kamienie szlachetne są wydobywane ze skał. Patrząc na skałę możesz stwierdzić czy zawiera te minerały. Jeśli kamienie te mogą być wydobywane, będzie to pokazane w strukturach przemysłowych: Surowce. Tak jak @95kamieniołomy, kopalnie kamieni szlachetnych muszą być umieszczone blisko skał, potrzebują robotników i dostępu do dróg. Są również zagrożone zawałem więc upewnij się by zbudować blisko @81dom&architekta. @PKopalnie kamieni szlachetnych są miejscami pełnymi kurzu i mieszkańcy królestwa nie chcą mieszkać blisko nich. @PPrzeczytaj więcej o kopalniach kamieni szlachetnych w starożytnym Egipcie klikając @382tutaj."
        }
    }
    message_building_sphinx {
        id: 362,
        
        size [30, 20]
        title {
            text: "Sfinks",
        }
        content {
            text: "Sfinks jest wykutym w skale obrońcą piramidy. @PAby zbudować Sfinksa, musisz najpierw znaleźć dobre miejsce. Wybierz opcję 'Sfinks' ze Struktur Religii: lista - monumenty. Pokaże się odcisk Sfinksa. Gdy przesuniesz go na dobre miejsce będzie zielony, na złe - czerwony. Gdy pokaże się zieleń - znalazłeś pokłady skalne, czyli miejsce nadające się na wykucie w nim sfinksa. Kliknij klawiszem myszy, a kamień ukaże się twym oczom. @PTeraz @363kamieniarze i @363stolarze mogą zabrać się do pracy, pod warunkiem że masz dość drewna. Stolarze budują rusztowania, po których kamieniarze będą się wspinać ciosając rzeźbę. @PKliknij prawym przyciskiem myszy na temat Sfinks aby odwiedzić @369budowę&i&głównego&budowniczego, a zda ci on raport z przebiegu prac. @L@LKliknij @391tutaj aby przeczytać o słynnym sfinksie."
        }
    }
    message_construction_guilds {
        id: 363,
        
        size [30, 20]
        title {
            text: "Gildie budowlane",
        }
        content {
            text: "Bez gildii budowlanych, nie będziesz mógł stworzyć budowli ku czci Faraona. @PIstnieją cztery główne gildie: stolarze, murarze, kamieniarze i rzemieślnicy. Chociaż zwykli robotnicy z @8obozów pracy są konieczni przy budowie, potrzebujesz specjalistów z cechu aby wznosić większość budynków takich jak piramidy, sfinks, mastaby, Świątynie Słońca, mauzolea i obeliski. Każda budowla wymaga szczególnego cechu budowlanego. @PGildie budowlane musi posiadać dostęp do dróg i źródło siły roboczej. Gildie stolarzy muszą posiadać zapasy drewna. Murarze i kamieniarze czekają na budowie na materiały. Rzemieślnicy potrzebują farby i gliny do prac wykończeniowych w grobowcach.    @PPonieważ panuje tu hałas, mieszkańcy królestwa nie lubią mieszkać blisko gildii. @L@LAby dowiedzieć się więcej o różnych gildiach w starożytnym Egipcie, Przeczytaj wprowadzenia o @386murarzach, @385kamieniarzach, @389stolarzach i @472rzemieślnikach."
        }
    }
    message_building_brickworks {
        id: 364,
        
        size [30, 20]
        title {
            text: "Wypalacze cegieł",
        }
        content {
            text: "Wypalacze cegieł produkują cegły z @92gliny i @89słomy. Cegły są używane w budowie i mogą być @47eksportowane. @PGdy wypalacze cegieł posiadają siłę roboczą i dostęp do dróg, potrzebują też zapasów surowca. Wypalacze cegieł potrzebują zarówno słomy jak i gliny. Słoma jest produkowana na @89farmie&zbożowej, a glina jest kopana w  @92gliniankach. Oba surowce mogą również być importowane od @47partnerów&handlowych.  @PGdy wypalacze cegieł produkują cegły, budowa będzie szła naprzód. Gdy partia cegieł jest gotowa trafia ona do @4magazynu. @PWypalacze cegieł są @56kiepskimi&sąsiadami. @L@LKliknij @390tutaj to dowiesz się więcej o cegłach w starożytnym Egipcie."
        }
    }
    message_building_warship {
        id: 365,
        
        size [30, 20]
        title {
            text: "Okręt wojenny",
        }
        content {
            text: "Okręty patrolują wody, taranując inne statki lub zasypując je gradem strzał. Okręty mogą również atakować wojska na ziemi pod warunkiem, że są dość blisko brzegu. @L@LAtak - Priorytety @LNiezależnie od tego rozkaz okręt otrzyma, jego kapitan zawsze ma pewne priorytety. Są to: @L@LStatki transportowe z żołnierzami wroga na pokładzie. @LKapitan wie, że jego misja zawiedzie jeśli żołnierze ci nie trafią na ląd.  Jeśli jakieś statki transportowe są w zasięgu, zaatakuje je jako pierwsze. @L@LOddziały wroga, które wylądowały na ląd. @LDrugi priorytet kapitana to wojska, które są już na lądzie. Jeśli statki transportowe znajdują się już przy brzegu, odnajdzie je i ukarze ich zapędy gradem strzał. @L@LOkręty wojenne. @LOkręty wroga to trzeci priorytet. Zostaną one staranowane, pod warunkiem że nie są to transporty wroga z wojskiem na pokładzie.   @L@LPuste statki transportowe. @LPuste statki transportowe to ostatni priorytet Zostaną one zaatakowane, jeśli nie ma innych opcji do ataku. @L@LTwój kapitan reaguje szybko na zmieniającą się sytuację. Opuści on pole walki, jeśli zajdą inne okoliczności wymagające obecności jego statku.  Na przykład, jeśli w chwili ataku na jakiś okręt do brzegu będzie zbliżał się transportowiec pełen wojska nieprzyjaciela, zawróci on i zaatakuje ten statek.   @L@LOkręt wojenny - Rozkazy @LWydawaj rozkazy okrętom poprzez klikanie na nich lub używając klawiszy. Okręty mogą wykonywać następujące rozkazy: @L@LZachować pozycję. @LGdy rozkażesz swym okrętom zachować pozycję, okręt ten nie ruszy się z miejsca. Będzie się bronił taranując pobliskie okręty wroga lub zasypując je gradem strzał (zobacz str. 180). Jeśli podczas gdy okręty są w formacji i wszystkie otrzymały rozkaz zachowania pozycji, formują zaporę w celu nie przepuszczenia przeciwnika na dalsze wody.   @L@LZaatakuj najbliższe statki. @LGdy otrzymają ten rozkaz okręty zaatakują pobliskich wrogów w małym obrębie rażenia. @L@LPatroluj i niszcz wszystkie jednostki. @LGdy wydasz tę komendę twoje okręty będą patrolować wody w poszukiwaniu wroga, którego natychmiast zaatakują.   @L@LNaprawa. @LGdyby zdarzyło się, że twój okręt zostanie uszkodzony, kliknij na klawisz, który odeśle statek do stoczni w celu dokonania napraw. Gdy stocznia zakończy naprawę okrętu, powraca on do swej macierzystej przystani. Jeśli okręt zostanie poważnie uszkodzony kapitan sam wyda rozkaz udania się do stoczni celem naprawy.   @L@LPowrócić do przystani. @LKliknij na tę opcję, a okręt powróci z powrotem do swej macierzystej przystani. @L@LAby przesunąć okręt kliknij na niego i na nowe miejsce. Gdy znajdzie się na miejscu, będzie wykonywał ostatni wydany rozkaz. Jeśli klikniesz na wroga, okręt będzie podążał za swym celem aż go nie zniszczy lub nie znajdzie się poza jego zasięgiem.  @L@LKliknij @184tutaj aby przeczytać więcej o walkach na morzu w starożytnym Egipcie."
        }
    }
    message_building_festival_square {
        id: 366,
        
        size [30, 20]
        title {
            text: "Plac festiwalowy",
        }
        content {
            text: "Zanim będziesz mógł zorganizować festiwal musisz najpierw posiadać plac festiwalowy (zobacz @51religię). Plac festiwalowy musi mieścić się na skrzyżowaniu dróg, ale nie wymaga siły roboczej. Każde miasto może mieć tylko jeden plac i na pewno wszyscy chcieliby @56mieszkać&blisko niego. @PJeśli nie odbywa się aktualnie żaden festiwal, plac świeci pustkami, nie przeszkadzając w organizacji ruchu w mieście. Podczas święta, wszyscy mieszkańcy zbierają się na nim w celu wspólnej zabawy. @PStarożytni Egipcjanie organizowali festiwale by świętować wiele okazji. Kliknij @393tutaj to dowiesz się więcej."
        }
    }
    message_figure_transport_ship {
        id: 367,
        
        size [30, 20]
        title {
            text: "Statek transportowy",
        }
        subtitle {
            text: "Statek transportowy",
        }
        content {
            text: "Statki transportowe pomagają przemieścić twe wojska przez rzekę oraz morze na odległe terytoria. Każda kompania może zostać przetransportowana, ale statek może transportować tylko jedną kompanię na raz. @L@LRozkazy Możesz wydać specjalne rozkazy.  Aby przemieścić statek transportowy z jednego miejsce na inne, kliknij na niego i na nowe miejsce. Możesz wydać następujące komendy: @L@LZachować pozycję. @LAby statek pozostał na swym miejscu wydaj tę komendę.  Jeśli statek transportowy zostanie zaatakowany kapitan będzie nim umiejętnie sterował tak, by zniszczenia były niewielkie. Ta opcja powinna być wydawana z rozwagą, ponieważ statki transportowe nie są dobrze wyposażone by bronić się same. @L@LUnikaj wroga. @LStatki transportowe, zwłaszcza te wypełnione żołnierzami, są zarówno cenne jak i bezbronne. Kliknij na tę komendę aby wydać okrętowi transportowemu rozkaz unikania starcia. Unikanie wroga to domyślne ustawienie dla tych okrętów, kapitan więc będzie stosował się do tych rozkazów nawet jeśli nie wydasz mu ich na czas i jeśli nie każesz mu inaczej.   @L@LZaładunek/rozładunek. @LAby załadować na statek kompanię żołnierzy najpierw kliknij klawisz załadunek i kompanię, którą chcesz przetransportować. Żołnierze wejdą na pokład, a okręt pokaże, że jest załadowany. Gdy klikniesz na informację na temat transportowców, zostanie to wyświetlone. @PAby pozwolić wojsku zejść na brzeg, kliknij wyładunek i przesuń kursor na miejsce gdzie chcesz umieścić kompanię. @L@LNaprawa.  @LGdyby twój okręt zostanie uszkodzony, kliknij na klawisz, który odeśle go do stoczni w celu dokonania napraw. Gdy stocznia zakończy naprawę okrętu, powraca on do swej macierzystej przystani. Jeśli okręt zostanie poważnie uszkodzony kapitan sam wyda rozkaz udania się do stoczni celem naprawy. @L@LWróć do przystani @LWydanie tego rozkazu powoduje powrót statku do @357przystani macierzystej."
        }
    }
    message_building_mausoleum {
        id: 368,
        
        size [30, 20]
        title {
            text: "Mauzoleum",
        }
        content {
            text: "Mauzoleum to wielki grobowiec dla faraonów i arystokracji.   @PAby zbudować mauzoleum, potrzebne są dostawy piaskowca i drewna, plus przynajmniej jeden @363cech&stolarzy, @363kamieniarzy jeden @8obóz&pracy. @PAby zbudować mauzoleum, w pobliżu wybranego miejsca musi znajdować się wielki pokład piaskowca lub musisz go dostarczyć z @4magazynu. Gdy posiadasz dość kamieni, robotnicy będą je transportować na miejsce budowy. Kamieniarze układają bloki kamienia dopóki nie zostanie ukończona pierwsza kondygnacja. Stolarze ustawią rampy i rusztowania. Możesz wybrać mauzoleum ze struktur religijnych: monumenty. Umieść mauzoleum, używając kolorowego odcisku jako wskaźnika (zielona poświata oznacza właściwe miejsce, czerwona - niewłaściwe). Gdy wybrałeś miejsce na budowę, wieśniacy z obozu pracy oczyszczą ziemię pod fundamenty. @PGdy fundamenty zostaną położone, zaczną pracę kamieniarze. Gdy magazyn zgromadzi bloki piaskowca, wieśniacy załadują je na sanie i będą transportować by kamieniarze mogli przystąpić do pracy nad drugą kondygnacją mauzoleum. Gdy druga kondygnacja jest ukończona mauzoleum jest gotowe. @L@LPrzeczytaj historię grobowców klikając @396tutaj."
        }
    }
    message_figure_construction_foreman {
        id: 369,
        
        size [30, 20]
        title {
            text: "Główny budowniczy",
        }
        content {
            text: "Gdy budowa rozpoczyna się, główny budowniczy dostarcza wszelkich szczegółów na temat stanu prac. Prowadzi on spis wszelkich używanych materiałów. Jeśli budowa nie posuwa się naprzód może on powiedzieć ci dlaczego tak się dzieje. Aby odwiedzić głównego budowniczego, kliknij prawym przyciskiem myszy na temat 'teren budowy'."
        }
    }
    message_building_monument_construction {
        id: 370,
        
        size [30, 20]
        title {
            text: "Budowa Monumentów",
        }
        content {
            text: "Aby pomyślnie zakończyć większość misji, musisz ukończyć przynajmniej jedną budowę. Możesz je budować w dowolnej kolejności. @PAby powstały budowle musisz posiadać @363cech&budowniczych i robotników z @8obozów&pracy, którzy dostarczą potrzebne materiały z @4magazynu. @362Sfinks i @372obeliski są konstruowane trochę inaczej. @G75 @PRobotnicy z miasta mogą pracować na więcej niż jednej budowie, a gdy Cię podkusi, możesz im tak rozkazać. Jednak uważaj, bo może to być nie najlepsze rozwiązanie. Łatwo jest bowiem w takiej sytuacji o nieefektywność gdy @363kamieniarze i robotnicy transportujący bloki nie współpracują z sobą.  Wieśniacy mogą dostarczyć materiały na jedna budowę podczas gdy kamieniarze czekają bezczynnie na dostawę na innej.   @PTa sytuacja będzie frustrująca dla twego @373ministra&monumentów, ale trudniej niż myślisz jest pogodzić ludzi od transportu kamieni z kamieniarzami.  Najlepiej jest uniknąć takich sytuacji przystępując do jednej budowy, a nie do kilku na raz. @PW związku z wielkimi rozmiarami niektóre budowle mogą być trudne do umieszczenia w skali miasta. Gdy są one wyjątkowo wielkie, możesz nie móc zobaczyć całego odcisku planowanej struktury. @PAby ocenić wybrane przez ciebie miejsce przytrzymaj klawisz 'M'. Podczas gdy klawisz 'M' jest wciśnięty odcisk budowli zostanie zamrożony w wybranym miejscu, i możesz wtedy zmieniać swój kąt widzenia mając ogląd całego miasta. Aby umieścić Budowlę w wybranym miejscu, kliknij klawiszem myszy. Aby dalej szukać właściwego miejsca puść klawisz 'M'. Odcisk budowli będzie się ponownie przesuwał z twoim kursorem. @PNiektóre budowle trzeba wykuć w skałach. Dotyczy to @492Abu&Simbel oraz @478grobowców&królewskich. @PAby dowiedzieć się więcej o budowach, przeczytaj poszczególne wprowadzenia na każdy temat. Są one umieszczone w menu pomocy. @L@LAby dowiedzieć się więcej o historii budów, kliknij na któryś z poniższych: @391sfinks, @392piramidy, @394mastaby i @396inne&budowle."
        }
    }
    message_building_mastaba {
        id: 371,
        
        size [30, 20]
        title {
            text: "Mastaby",
        }
        content {
            text: "Mastaby to wielkie budowle dla arystokracji. Kiedyś sam zapragniesz mastaby jako miejsca twego wiecznego spoczynku. @PAby zbudować mastaby, musisz dostarczyć wielkie ilości cegieł z @4magazynu oraz @363cechu&murarzy i wieśniaków z @8obozów&pracy. @PPierwszy krok do zbudowania mastaby to znalezienie właściwego miejsca. Będziesz wiedział czy znalazłeś właściwe miejsce jeśli ukaże się zielona poświata. Kliknij klawisz myszy, a miejsce zostanie zachowane. Pale oznaczają wszystkie rogi planowanej budowli. @PGdy miejsce zostanie już ustalone, murarze i robotnicy zabierają się do dzieła. Wieśniacy ciągną sanie załadowane cegłami, a murarze umieszczają je we właściwym miejscu. @PZmarli potrzebują wiele przedmiotów aby udać się na Pole Trzcin, będziesz więc musiał zapewnić im wszystkie doczesne @374przedmioty. Twój @373minister&budownictwa powie ci jakich przedmiotów potrzebujesz. Odwiedź @369głównego&budowniczego i dowiedz się o stanie zaawansowania budowy mastaby. Kliknij @370tutaj by znajdź więcej na temat budowy. @L@LKliknij @394tutaj aby dowiedzieć się więcej o mastabach w starożytnym Egipcie."
        }
    }
    message_building_obelisk {
        id: 372,
        
        size [30, 20]
        title {
            text: "Obeliski",
        }
        content {
            text: "Obeliski symbolizują promienie słońca i wielkie osiągnięcia. @PObeliski wykonane są z wielkich głazów @95granitu, a cały granit na budowę musi być przechowywany w @4magazynach zanim trafi na budowę. @PPrzesuń kursor po terenie aby znaleźć miejsce na obelisk. Jeśli zobaczysz zielony odcisk budowli, możesz go w tym miejscu postawić.   @PGdy wybierzesz właściwe miejsce, zostanie tam przetransportowany granit z miasta. Stolarze z @363cechu budują rusztowanie, a @363kamieniarze wykuwają w granicie przecudne wzory. Nie potrzebujesz usług wieśniaków aby budować obelisk. @PKliknij prawym przyciskiem myszy na temat 'budowle' aby odwiedzić @369głównego&budowniczego, który zda świeżą relację z postępu budowy. @L@LObeliski pięły się ku niebiosom przez tysiące lat. Kliknij @397tutaj to dowiesz się więcej starożytnych budowlach."
        }
    }
    message_overseer_monuments {
        id: 373,
        
        size [30, 20]
        title {
            text: "Minister monumentów",
        }
        content {
            text: "Minister monumentów powie ci, co wstrzymuje rozpoczęcie budowy monumentu.  Zarządza też wysyłką @374darów&pogrzebowych do grobowców, które ich wymagają.  Aby poznać postęp samych prac, kliknij budowę prawym przyciskiem myszy i odwiedź kierownika budowy."
        }
    }
    message_burial_provisions {
        id: 374,
        
        size [30, 20]
        title {
            text: "Przedmioty w grobowcu",
        }
        content {
            text: "Aby zapewnić zmarłym wszelkie przedmioty, które towarzyszyły im w życiu doczesnym musisz je dostarczyć do grobowców. Możesz również pomyśleć o zapewnieniu zmarłym pewnych niezbędnych przedmiotów do życia wiecznego: barki i sarkofagu. Budowle nie będą ukończone dopóki nie zapewnisz wszystkich tych przedmiotów. @373Minister&monumentów posiada listę wszelkich potrzebnych przedmiotów i ich wymagane ilości. Gdy jesteś gotowy, każ ministrowi wysłać je na miejsce budowy przed zamknięciem grobowca. @PNie musisz posiadać wszystkich potrzebnych materiałów w magazynie przed wysłaniem do monumentu. Możesz wysyłać mniejsze porcje wymaganego towaru. @PNiektóre przedmioty będziesz musiał sprowadzić z @47zagranicy. @L@LStarożytni Egipcjanie chowali wraz ze zmarłymi wiele rzeczy. Kliknij @395tutaj to dowiesz się co Egipcjanie brali z sobą do grobu."
        }
    }
    message_building_stepped_pyramid {
        id: 375,
        
        size [30, 20]
        title {
            text: "Piramida schodkowa",
        }
        content {
            text: "Piramida schodkowa, pierwsza jaką budowano w Egipcie to gigantyczne schody do nieba. Wykonane były całkowicie z @95kamienia, chociaż potrzebne były do ich wykonania drewniane rampy aby wnosić kamień na wyższe kondygnacje. Potrzebujesz zatem @363cechu&stolarzy i @363kamieniarzy, a także wieśniaków do ciągnięcia sań z kamieniem. Kamień przechowywany jest w @4magazynach, a gdy kamieniarze będą gotowi, wieśniacy wożą kamień na budowę. @PPiramidy schodowe są w pięciu różnych rozmiarach: małe, średnie, wielkie, Kompleksy piramid i wielkie kompleksy piramid. Odwiedź głównego budowniczego i @373ministra&budownictwa aby uzyskać więcej informacji. Wprowadzenie @370budowle&budowa mogą również być pomocne. @L@LKliknij @392tutaj to dowiedz się więcej o Imhotep's innowatina: Piramida Schodkowa"
        }
    }
    message_osiris_sebek_min {
        id: 376,
        
        size [30, 20]
        image {
            id: 42,
            pos [15, 15]
        }
        title {
            text: "Ozyrys, Sebek i Min",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Rola Ozyrysa w religii Egiptu zmieniała się przez tysiąclecia. Wraz ze swą siostrą Isis i bratem Setem, był jednym z najwcześniejszych bogów i członkiem Eannead (zobacz @399religia). @L@LMit, który przedstawia Ozyrysa łączy go z rolnictwem, Nilem i pogrzebami. Ra-Atum dał Ozyrysowi władzę w starożytnym Egipcie. Ozyrys poślubił siostrę, Isis, i nauczał swój lud jak uprawiać ziemię. Po tym jak nauczył Egipcjan uprawy roli, opuścił Egipt, a Isis przejęła po nim schedę. Rządziła dobrze, ale Seth, podczas nieobecności Ozyrysa zaczął przeciwko niemu knuć spisek. Zaprosił go na wielką ucztę i na niej pokazał wspaniale inkrustowaną trumnę. Chciał ją ofiarować temu, kto najlepiej się w niej zmieści. Gdy Ozyrys wszedł do trumny, Seth zamknął wieko i wrzucił ją do Nilu. Isis zdołała wyłowić go z rzeki, ale Seth złapał go i posiekał na kawałki. Isis w rozpaczy rozpłakała się, a jej łzy spowodowały powódź. W końcu pozbierała kawałki ciała Ozyrysa, prócz jego genitaliów które zjadły ryby. Owinęła jego szczątki w płótno tak jak mumię. Ozyrys został bogiem świata podziemnego i głównym sędzią, który decydował o wprowadzeniu zmarłych w ten świat. @L@LSebek, bóg krokodyl, był bogiem płodności czczonym zwłaszcza w Fayuum, chociaż znany był w całym Egipcie. Jego imię można przetłumaczyć jako 'obserwujący ciebie.' Min, bóg odrodzenia, również był kojarzony z płodnością męską i czczony w całym kraju."
        }
    }
    message_ra_maat_horus {
        id: 377,
        
        size [30, 20]
        image {
            id: 18,
            pos [15, 15]
        }
        title {
            text: "Ra, Ma'at i Horus",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Ra uważany był za głównego boga w całej historii Egiptu. Jako pradziad wszystkich pozostałych bóstw w Eannead, był ostatecznym stwórcą i bóstwem słońca. @L@LMa'at była bóstwem sprawiedliwości, również kojarzonym z prawdą i porządkiem. Strusie pióro, które nosiła we włosach kładzione było na szali wraz z sercem zmarłego, podczas ostatniego kroku do życia wiecznego. @L@LHorus był często kojarzony z faraonami. Był synem Ozyrysa i Isis i pomścił śmierć ojca Ozyrysa. Horus przedstawiany był jako sokół. "
        }
    }
    message_ptah_amon_thoth {
        id: 378,
        
        size [30, 20]
        image {
            id: 3,
            pos [15, 15]
        }
        title {
            text: "Ptah, Amani, Thoth",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Ptah był bogiem rzemieślników i kojarzony był z faraonami z Memphis, którzy jako pierwsi zjednoczyli Egipt (zobacz @399religię). Pomagał on rzemieślnikom w pracach w Deir El-Medina, gdzie powstały groby królewskie. @L@LAmnawas - bóg słońca, zwłaszcza kojarzony ze świtem. Zyskał na znaczeniu w czasie XII Dynastii gdy królowie Teb zdobyli kontrolę nad Egiptem. @L@LThoth był bogiem mądrości i nauki, często uważany za skrybę wśród innych bóstw. Związany był z Hermopolis."
        }
    }
    message_seth_anubis_sekhmet {
        id: 379,
        
        size [30, 20]
        image {
            id: 117,
            pos [15, 15]
        }
        title {
            text: "Seth, Anubis i Sekhmet",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Seth, brat @376Ozyrysa, bóg zniszczenia. Na początku, Seth był obrońcą Dolnego Egiptu. Gdy Górny Egipt zdobył większe znaczenie, bóstwo opiekuńcze, @377Horus, stało się bardzo ważne, a Seth odszedł w cień. @L@LAnubis, bóg śmierci był bogiem balsamistą. Przedstawiany jako szakal, Anubis chronił zmarłych. @L@LSekhmet była bóstwem wojny. Sekhmet - żona Ptaha, zniszczyła to co on stworzył. Egipcjanie czcili ją w nadziei, że będzie łaskawa i nie wybuchnie gniewem."
        }
    }
    message_bast_isis_hathor {
        id: 380,
        
        size [30, 20]
        image {
            id: 28,
            pos [15, 15]
        }
        title {
            text: "Bastet, Isis i Hathor",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Bast, kobieta z głowa kota lub lwicy, była bóstwem domu, ognia i kobiet ciężarnych. Chroniła domu na wszelkie sposoby, zarówno perswazją jak i siłą. Była bóstwem opiekuńczym Bubastis. @L@LIsis, żona @376Ozyrysa i matka @377Horusa, owinęła szczątki Ozyrysa i złożyła jego ciało z powrotem. Odtąd uważana była za bóstwo uzdrowień. Często jest przedstawiana wraz ze swoim synem. @L@LHathor był bóstwem radości, miłości i festiwali. Przedstawiana jako krowa była bóstwem opiekuńczym miast Dendera, Memphis, Cusae, i Gebelein."
        }
    }
    message_history_malaria {
        id: 381,
        
        size [30, 20]
        image {
            id: 118,
            pos [15, 15]
        }
        title {
            text: "Malaria",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Malaria była jednym z zagrożeń związanych z życiem w pobliżu mokradeł. Malaria powodowana była przez pasożyty roznoszone przez komary zwłaszcza groźne w nocy. Jej symptomem była gorączka, po której następowały skurcze mięśni, poty i zmęczenie. Niektóre przypadki zachorowań kończyły się śmiercią. @L@LAby zapobiec ukąszeniom komarów, starożytni Egipcjanie używali moskitier nad swymi łóżkami. Herodot, grecki historyk, zamieścił na ten temat wzmiankę, w której pisze o umieszczaniu przez Egipcjan łóżek tak wysoko, by komary nie mogły ich dosięgnąć."
        }
    }
    message_history_jewelry {
        id: 382,
        
        size [30, 20]
        image {
            id: 33,
            pos [15, 15]
        }
        title {
            text: "Jubilerzy",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Jubilerzy wytwarzali z kamieni szlachetnych i półszlachetnych wyroby takie jak naszyjniki, kolie, pasy i inne dodatki. Najpierw wiercili w kamieniu dziurkę, przez którą przewlekali nić. Jubilerzy byli również mistrzami w układaniu mozajek. @L@LZe scen zamieszczonych na grobowcach wiemy że karłowaci osobnicy często byli zatrudniani w tym fachu."
        }
    }
    message_history_hunting {
        id: 383,
        
        size [30, 20]
        image {
            id: 119,
            pos [15, 15]
        }
        title {
            text: "Myślistwo",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "W porównaniu z produktami pochodzącymi z farm, myślistwo nie dostarczało aż tyle żywności. Mimo to arystokracja uwielbiała polowania, a faraonowie przechwalali się swoimi zdolnościami myśliwskimi. Gazele, antylopy, byki, owce, strusie  - to główne cele myśliwych, chociaż niektórzy polowali na lwy, hieny i lampatry (głównie dla sportu lub by trzymać je potem w klatce). Myśliwi używali łuków, strzał i dzid. @L@LEgipcjanie również lubili polować na hipopotamy i ptactwo wodne. Grupy mężczyzn wspólnie polowały na hipopotamy używając do tego specjalnych dzid przymocowanych do liny, podobnie jak dziś używa się harpuna.  @L@LPtactwo wodne zabijano włóczniami, podobnymi w działaniu do bumerangu. Pomocnicy, głównie rodzina, zbierali ranne i martwe ptactwo. Ptaki łapano także w sieci, które kładziono na polu. Posypywano je ziarnem i gdy ptaki siadały zwabione żywnością zbierano końce sieci."
        }
    }
    message_history_priests {
        id: 384,
        
        size [30, 20]
        image {
            id: 120,
            pos [15, 15]
        }
        title {
            text: "Kapłani",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Spora część ludności Egiptu była kapłanami. Ich rola nie ograniczała się wyłącznie do religii. Ponieważ starożytny Egipt był państwem teokratycznym, kapłani często piastowali stanowiska administracyjne, niekiedy będąc sędziami. @L@LOznaką kapłana była jego czystość. Przed wejściem do świątyni każdy z kapłanów musiał dokonać obrządku oczyszczenia, zgolić włosy aby nie roznosić wesz. W zależności czyim był sługą nie mógł spożywać określonych rodzajów żywności. Kapłani posiadali własne szaty i białe sandały. Najwyżsi rangą kapłani przystrajali się niekiedy skórami lampartów. @L@LGłównym zajęciem kapłanów było wzywanie i karmienie bóstw. Każda świątynia posiadała posążek bóstwa opiekuńczego. Kapłani mieli swoje obowiązki. Niektórzy byli odpowiedzialni za dobre żywienie bóstwa. Używając żywności, która była ofiarowana przez poddanych lub produkowana na terenach należących do świątyni, kapłani przygotowywali strawę dla bóstw. Po spożyciu jej przez bóstwa kapłani zjadali resztę. Kapłani również ubierali bóstwo, myli je i zabawiali. Czasami wynoszono bóstwo poza mury świątyni i obnoszone po mieście(zobacz @393festiwale). @L@LKapłani dzielili się na wiele klas. Większość elity mianowana była przez Faraona - Wysocy Kapłani i Pierwszy Prorok. Wysoki kapłan był najwyższym autorytetem w Świątyni i często był doradcą faraona. Pod nim był zastępca Wysokiego Kapłana lub drugi Prorok, który nadzorował poszczególne funkcje w świątyni i na jej terenach - budowy i farmy. Poniżej nich byli kapłani odpowiedzialni za poszczególne funkcje, takie jak mycie bóstw i zapewnianie im rozrywki. Większość kapłanów pracowała raz na trzy miesiące."
        }
    }
    message_history_stonemasons {
        id: 385,
        
        size [30, 20]
        image {
            id: 121,
            pos [15, 15]
        }
        title {
            text: "Gildia kamieniarzy",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Kamieniarze nadzorowali @193kopalnie, budowy @392piramid oraz inne budowle. Podczas gdy znali oni tajemnice wydobywania kamieni z kamieniołomów, nie wykonywali tych prac sami. Siła robocza pochodziła z obozów pracy. Wieśniacy z najniższych klas, a niekiedy niewolnicy, wykonywali najcięższe zajęcia. Kamieniarze nadzorowali ten proces. Oprócz wielkich projektów, fachowość kamieniarzy wykorzystywana była w budowaniu domów."
        }
    }
    message_history_bricklayers {
        id: 386,
        
        size [30, 20]
        image {
            id: 122,
            pos [15, 15]
        }
        title {
            text: "Gildia murarzy",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Techniki układania cegieł nie zmieniły się bardzo na przestrzeni wieków. Surowce pozostały te same: @390cegła i zaprawa. W starożytnym Egipcie, zaprawa robiona byłą z mieszanki gliny , piasku i słomy. Murarze nakładali zaprawę drewnianą kielną. Używali sznurków z odważnikiem żeby zachować proste ściany."
        }
    }
    message_history_scribes {
        id: 387,
        
        size [30, 20]
        image {
            id: 21,
            pos [15, 15]
        }
        title {
            text: "Skrybowie",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Skrybowie (lub sesh), byli w całym Egipskim społeczeństwie i rządzie, a zaangażowani byli we wszystkie sprawy państwa. Starożytni Egipcjanie zapisywali wszystko, a skrybowie byli jedynymi osobami mogącymi sprawować tę funkcję. Spisywali podatki, bilans eksportu i importu, a czasami towarzyszyli armii i spisywali wydarzenia. Mieszkańcy korzystali z ich usług przy spisywaniu dokumentów, testamentów i listów. @L@LNarzędziami skryby był papirus, paleta z dwoma kałamarzami (czarnym i czerwonym), naczynie z wodą i trzcinowe piórka. @L@LNieliczni skrybowie potrafili używać hieroglifów; były one zarezerwowane w świątyniach i na budowach. W codziennym użytku używano prostszych wersji pisma zwanego hieratycznym.  @L@LJęzyk pisany składał się z 700 znaków i symboli, przedstawiających pewne idee. Nie używano samogłosek więc możemy dziś tylko spekulować jak brzmiała egipska mowa."
        }
    }
    message_history_immigration {
        id: 388,
        
        size [30, 20]
        image {
            id: 123,
            pos [15, 15]
        }
        title {
            text: "Immigracja",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Egipt miał dość stabilną ekonomię i stałe zapasy żywności produkowane dzięki ciągłym powodziom. Sąsiedzi Egipcjan wiedzieli o tym i wielu z nich emigrowało do Egiptu. @L@LNiektórzy imigranci przybywali by handlować. Wykopaliska świadczą o tym, że większe miasta, takie jak  Memfis posiadały nie-egipskie osiedla. Handlarze z zagranicy przedstawiani są na grobowcach z okresu Średniego i Nowego Królestwa.  Niektórzy mieszkańcy z obcych krajów, takich jak Libia, w wielkiej liczbie odwiedzali tereny Egiptu. Do XII dynastii, Libijczycy okupowali wielkie obszary zachodniej delty i kolonizowali wschodnią deltę. @L@LNiektórzy przybywali do Egiptu w mniej szlachetnych celach. @181Najeźdźcy często zostawali gdy ich władza dobiegała końca. Niektórzy z nich otrzymywali z czasem te same prawa co rdzenni mieszkańcy, czasami nawet piastowali wysokie urzędy."
        }
    }
    message_history_carpenters {
        id: 389,
        
        size [30, 20]
        image {
            id: 124,
            pos [15, 15]
        }
        title {
            text: "Stolarstwo",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Stolarze wykonywali wiele przedmiotów codziennego użytku. @192Drewno było dość rzadkie, więc stolarze byli oszczędni w gospodarowaniu tym materiałem. Importowane drewno było również używane, ale wyroby były dość drogie i mogli sobie na nie pozwolić tylko bogaci mieszkańcy królestwa. @L@LStolarze były wyposażeni w siekiery, piły i heble. Siekierą stolarz odcinał wszelkie zbędne konary, piłą przycinał drewno na rozmiar, a heblem pozbywał się wszelkich nierówności powierzchni. @L@LGotowe produkty sprzedawane były wśród bogatszej ludności. Najbardziej poszukiwane były szafy, łóżka, drzwi, krzesła i meble. Być może najważniejsze były jednak trumny. Zamiast gwoździ używano kołków. Niektóre wyroby były wspaniałe, posiadały ozdobne powierzchnie i wyszukane zdobienia. @L@LStolarze byli również potrzebni na budowie. Sufity były często bogato zdobione i wspierały się na rzeźbionych kolumnach. @L@LStolarstwo zmieniło się niewiele na przestrzeni wieków, narzędzia też pozostały te same. Głównym wynalazkiem stała się wiertarka. Za czasów Nowego Królestwa używano wiertarki przy wierceniu dziur na kołki."
        }
    }
    message_history_bricks {
        id: 390,
        
        size [30, 20]
        image {
            id: 125,
            pos [15, 15]
        }
        title {
            text: "Cegły",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Cegły były idealnym materiałem do budowy. Przy ich użyciu domy były chłodne nawet podczas gorącego lata. Robiono je mieszając glinę ze słomą. Tak uformowane cegły wkładano do wody, a gdy słoma gniła, cegły wiązały. Potem suszono je na słońcu i były gotowe do użycia i @386murarze mogli przystąpić do dzieła."
        }
    }
    message_history_sphinx {
        id: 391,
        
        size [30, 20]
        image {
            id: 8,
            pos [15, 15]
        }
        title {
            text: "Sfinks",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Sfinks, kojarzony z Amonem miał ciało lwa i głowę króla. W Egipcie było wiele sfinksów, ale najsłynniejszym z nich był Wielki Sfinks w Gizie.  @L@LZbudowany około 2500 p.n.e., wielki sfinks chronił piramidę Khafra i spoczywa w miejscu gdzie kiedyś był kamieniołom. Jego oblicze przedstawia ponoć Khafrę. Sfinks ma 60 metrów długości i 20 wysokości. Wyrzeźbiony jest w piaskowcu. @L@LSfinks był zakopany w piasku przez niemal całe swe istnienie. Legenda mówi, że Thutmose IV, zanim został faraonem zasnął podczas polowania w miejscu gdzie jest Sfinks. We śnie Sfinks powiedział mu, że gdy go odkopie zostanie faraonem. Thutmose uczynił to i został władcą Egiptu w 1425 p.n.e. Zapisał to wydarzenie i umieścił je na stalli między łapami Sfinksa. @L@LWielki Sfinks został na powrót zakopany, a odkopano go dopiero w latach 30-tych XX wieku. Nie wiadomo czy da się go ocalić..."
        }
    }
    message_history_pyramids {
        id: 392,
        
        size [30, 20]
        image {
            id: 39,
            pos [15, 15]
        }
        title {
            text: "Piramidy",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Ludzie wciąż spekulują jak powstały piramidy. Jest zagadką jak Egipcjanie mogli wznieść tak wielkie budowle bez dźwigów, podnośników i nowoczesnej technologii. @L@LBudowa piramidy zaczynała się od wyznaczenia właściwego terenu i planu pod jej budowę. Wezyr, druga osoba po faraonie, zaczynał cały projekt wraz z architektami królewskimi(znanymi jako medjeh nesu). Architekci byli odpowiedzialni za dobór materiałów i ich transport. @L@LGdy teren został wybrany, astronomowie ustalali położenie na osi północ - południe. Wtedy mierniczy wytyczali piramidę przy użyciu lin na tyle silnych by nie ulegały rozciągnięciu. Następnie równano teren, zapewne zalewając go wodą by ustalić jego idealną powierzchnię. @L@LPo tych wszystkich przygotowaniach można było rozpocząć budowę. Podczas uroczystego rozpoczęcia budowy faraon zaznaczał kąty piramidy palami, rozciągał pomiędzy nimi sznur i wmurowywał kamień węgielny. @L@LOdtąd @385kamieniarze i @155robotnicy brali sprawy w swoje ręce. Kamieniarze wykuwali podziemne komnaty, włącznie z komorą grobowca. Potem następował mozolny proces transportowania surowca - kamiennych bloków, a niektóre z nich ważyły ponad 2,5 tony. Kamienne bloki transportowano na saniach, a drewniane rampy stawiano wtedy gdy kamienie te miały trafić na wyższe kondygnacje. Piramidę wykańczano lepszej jakości kamieniem od zewnątrz. @L@LNiektóre piramidy stały samotnie, ale często ustawiane były całe kompleksy piramid. @L@LKształt piramid zmieniał się wraz z nowymi technikami budownictwa. Pierwsza piramida Djosera - Piramida Schodkowa - nie posiada wygładzonych, prostych ścian. Zbudowana około 2620 p.n.e., piramida ta jest konstrukcją składającą się z kilku płaskich kwadratów umieszczonych jeden nad drugim. Pierwsza prawdziwa piramida - Piramida Snofru, zbudowana około 2550 p.n.e. posiada wygładzone ściany. Ta technologia została użyta potem przy budowie kolejnych piramid. Największa piramida - Khufu (Cheopsa) ma wymiary 230 x 230 metrów i wysokość 146 metrów. Unikalną jest piramida Snofru - zgięta piramida. Kąt ścian tej piramidy jest złamany w około dwóch trzecich wysokości. Spekuluje się , że architekci chcieli przez to uniknąć zawalenia się piramidy pod własnym ciężarem (taki los spotkał wcześniejszą piramidę)."
        }
    }
    message_history_festivals {
        id: 393,
        
        size [30, 20]
        image {
            id: 126,
            pos [15, 15]
        }
        title {
            text: "Festiwale",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Festiwale w Starożytnym Egipcie były świętami radości. Jadła było pod dostatkiem, a piwo lało się strumieniami. Organizowano je z wielu okazji: ku czci bóstw, z okazji zbiorów i aby uczcić długowieczność faraona. Ostatnie pięć dni w roku Egipcjanie świętowali, a festiwale organizowano również w trakcie roku. @L@LW czasie trwania festiwali ku czci bóstw, wszyscy mieli nieograniczony dostęp do swych bogów. Centralnym punktem festiwali była procesja. Podczas festiwali, zazwyczaj przechowywana w świątyni statuetka bóstwa była ubierana w szaty i obnoszona po mieście przez kapłanów. Gdy kapłani odpoczywali, tłum mógł zadawać pytania bogom. Kapłani kłaniali się na znak pozytywnej odpowiedzi bóstwa, a gdy odpowiedź była negatywna odchylali ciało do tyłu. Na koniec festiwalu bóstwo powracało do świątyni. @L@LNiekiedy bóstwo wędrowało dalej niż zwykle na łodzi. Na przykład podczas festiwalu Opet, Amun podróżował z Karnak do południowej kaplicy w Luksorze. Płynął wtedy po Nilu. Opet był jednym z najradośniejszych festiwali i trwał od 11 do 27 dni. @L@LJeśli faraon sprawował władzę ponad 30 lat odprawiano festiwal heb-sed. Przypadał on na trzydziesty rok panowania władcy, a głównym jego punktem był bieg faraona, którym udowadniał że jest ciągle w pełni sił. Niektórzy faraonowie nie czekali 30 lat, i odprawiali festiwale heb-sed wcześniej. @L@LBez wątpienia, Egipcjanie wszelkich zawodów i klas wielbili festiwale i korzystali z jego uciech. Był to wszakże czas odpoczynku od codziennych zajęć."
        }
    }
    message_history_mastaba {
        id: 394,
        
        size [30, 20]
        image {
            id: 127,
            pos [15, 15]
        }
        title {
            text: "Mastaba",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Najwcześniejsi faraonowie i arystokracja grzebani byli w mastabach, które przykrywały wieko grobowca. Na początku były one dość proste i widniał na nich jedynie napis, potem jednak były one coraz bogatsze i dobudowywano do nich kaplice. Mastaby są uważane za pierwowzory piramid, a piramida Djosera z pewnością była najpierw mastabą."
        }
    }
    message_history_burial_provisions {
        id: 395,
        
        size [30, 20]
        image {
            id: 26,
            pos [15, 15]
        }
        title {
            text: "Dary pogrzebowe",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "W grobowcach składano przedmioty, które będą potrzebne zmarłym w życiu pozagrobowym. Były to narzędzia, które służyły zmarłemu do wykonywania zawodu, jedzenie lub rzeczy osobiste na przykład biżuteria, instrumenty muzyczne, przybory do makijażu i toalety, które używał w życiu doczesnym. Grobowce mieściły statuetki zwane szabtami. Jeśli zmarły miał wykonać jakąś pracę w życiu pozagrobowym szabty robiły to za niego."
        }
    }
    message_history_other_monuments {
        id: 396,
        
        size [30, 20]
        image {
            id: 1,
            pos [15, 15]
        }
        title {
            text: "Inne Monumenty",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Starożytny Egipt mógł się poszczycić wieloma zabytkami takimi jak @397obeliski, @394mastaby, @392piramidy, @391sfinksy, a także mauzolea i Świątynie Słońca. @L@LSłońce było uważane za dawcę życia i wiele świątyń zostało zbudowanych w całym Egipcie, w szczególności w Piątej Dynastii. Najbardziej godna uwagi jest świątynia w Abu Gharb, kilometr na północny wschód od piramidy Sahura. Dwie świątynie słońca zostały tutaj zbudowane i były miejscem składania ofiar ze zwierząt. @L@LMauzolea i kaplice często były budowane nad grobowcami i służyły rodzinie zmarłego do składania darów. Ofiary miały zapewnić zmarłemu radość w życiu wiecznym. Każdy kto miał środki, budował kaplice dla członków swojej rodziny, a mauzolea mnożyły się w całym Egipcie."
        }
    }
    message_history_obelisk {
        id: 397,
        
        size [30, 20]
        image {
            id: 17,
            pos [15, 15]
        }
        title {
            text: "Obeliski",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Obeliski kojarzono ze słońcem. Reprezentowały one promienie słoneczne albo pierwszy kopiec nad którym świeciło słońce. Obeliski rzeźbione granitu ozdobione hieroglifami zwykle w parach były stawiane na zewnątrz świątyń. @L@LKsztłat obelisku był ociosywany w kamieniołomach, jeden niedokończony w Aswanie ujawnia szczegóły procesu wydobywania tak ogromnej części skały. Robotnicy używali tłuczków z dolerytu (skały magmowej) i wolno wyciosywali pożądany kształt. Obelisk w Aswanie nie został dokończony z powodu szczeliny, która powstała wewnątrz kamienia. @L@LNawet kiedy wyciosano obelisk ze skały, zagadką jest w jaki sposób go ustawiano. Współczesne próby ustawienia obelisku wykonywane zgodnie ze starożytnymi technikami nie powiodły się."
        }
    }
    message_history_linen_and_weaving {
        id: 398,
        
        size [30, 20]
        image {
            id: 24,
            pos [15, 15]
        }
        title {
            text: "Płótno i tkactwo",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Płótno utkane z @189lnu było dominującym materiałem w starożytnym Egipcie. Wełna bądź konopie służyły również do wyrobu materiałów, ale tkanina z płótna była uważana za lepszą. @L@LAby otrzymać gotowy materiał najpierw trzeba uprząść nić z włókien lnu. Prząśnicy siedzieli przed kopcami lnu, skręcali włókna i nawijali z nich kule. Następnie nić nakręcano na wrzeciono i tkano materiał. @L@LEgipcajnie używali poziomego krosna z dwoma równoległymi rzędami nici usytuowanego na podłodze. Tkacze siedzieli na stołkach po obu stronach krosna przesuwając czółenko w przód i w tył, w ten sposób tkali materiał. @L@LPodczas Nowego Królestwa pionowe krosna zastąpiły poziome. Pionowe krosna ułatwiły pracę tkaczom, którzy mogli wygodniej siedzieć przy tkaniu. @L@LW większości tkaczami były kobiety, które jednocześnie należały do haremu faraona."
        }
    }
    message_history_religion {
        id: 399,
        
        size [30, 20]
        image {
            id: 43,
            pos [15, 15]
        }
        title {
            text: "Religia",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Religia Starożytnego Egiptu stworzyła wielki panteon wielkich i pomniejszych bóstw. Większość miast, a nawet poszczególni obywatele, mieli własne bóstwa opiekuńcze, a obrzędy nadawały znaczenia i ważności poszczególnym bogom i bóstwom. @L@LJednym z najwcześniejszych wierzeń był Eannead (grupa dziewięciu bóstw). System ten wykreował boga Atum, który kojarzony był z Ra i stał się Ra-Atum. Ra-Atum, chociaż był pierwiastkiem męskim, dał nowe życie potomstwu, bliźniętom Szu i Tefnut. Szu był bogiem powietrza, a Tefnut boginią porządku świata. Szu i Tefnut mieli z kolei czwórkę dzieci: Izis, Ozyrysa, Nephthys i Seta. Dziewiątym bóstwem jest Horus, syn Isis i Ozyrysa. Ra odseparował się w końcu od Atum i stał głównym bóstwem Eannead. System ten zdominował okres przeddynastyczny, a Ra pozostał głównym bogiem całego starożytnego Egiptu.  @L@LGdy Hor-Aha, znany niektórym jako Menes, zjednoczył Dolny i Górny Egipt, jego przekonania i wiara w Ptaha, boga stwórcę, zmieniły system wierzeń. Menes twierdził, że wszystkie bóstwa z panteonu Eannead były wcieleniami Ptaha. Mimo tego, Ra pozostawał bóstwem głównym. @L@LInna teoria wyrosła w mieście Hermopolis w Górnym Egipcie. Jego mieszkańcy wierzyli w Ogdoad (grupę ośmiu bóstw). W Ogdoad, para mężczyzny i kobiety reprezentowała różne aspekty świata. Nun i Naunent reprezentował wodę, Huh i Hauhet nieskończoność, Kuk i Kauket były parą bóstw ciemności, a Amon i Amaunet bóstwami powietrza. @L@LZa czasów nowego Królestwa, Amon zdetronizował Ra jako główne bóstwo. Dominacja Amona trwała aż do czasów panowania Akhenatena. Akhenaten chciał wprowadzić monoteizm do Egiptu, twierdząc że Aton, którego ucieleśnieniem była tarcza słoneczna był jedynym bogiem. Podczas jego panowania, znanego jako okres Armana, Ahkenaten zamknął świątynie innych bogów. Po jego śmierci jednak szybko na powrót wprowadzono politeizm, a świątynie zostały otwarte."
        }
    }
    message_mission_naqada {
        id: 400,
        type: 3,
        size [40, 30]
        title {
            text: "Naqada",

        }
        subtitle {
            text: "Narodziny wsi",

        }
        content {
            text: "@PWitaj w starożytnym Egipcie, kraju Faraonów! Weźmiesz udział w wielkiej epickiej historii jednej z największych cywilizacji, która trwała przez ponad piętnaście stuleci i dwa tuziny pokoleń. Będziesz miał własną rodzinę i poprowadzisz ją przez pokolenia, od zarania dziejów po świt cywilizacji...do ustanowienia wielkiego imperium ...i jeszcze dalej.     @PNasza historia zaczyna się ponad pięć tysięcy lat temu, nad brzegami Nilu w miejscu zwanym Naqada. To tutaj garstka ludzi żyjących w klanach stara się przetrwać w ostrym klimacie i niesprzyjających warunkach. Będąc głową rodziny poprowadź swe gospodarstwo na tym suchym skrawku ziemi."
        }
    }
    message_mission_thinis_2 {
        id: 401,
        type: 3,
        size [40, 30]
        title {
            text: "Thinis",

        }
        subtitle {
            text: "Świt cywilizacji",

        }
        content {
            text: "@PPO wielu latach i kilku pokoleniach, twa rodzina osiedliła się na obszarze Thinis, w górnym Egipcie. Właśnie stąd garstka lokalnych władców chce rozciągnąć swoje panowanie na Dolny Egipt i wszystkie tereny wzdłuż rzeki aby zjednoczyć je pod jednym władcą.   @PUstanowienie miasta Thinis i jego rozwój, tak jak nic bardziej pokaże wartość tej konfederacji oraz pomoże jej zdobyć władzę nad Dolnym Egiptem i innymi frakcjami sięgającymi po koronę. Z czasem należy będzie zapewnić mieszkańcom rozrywki oraz zbudować wspaniałe świątynie ku czci lokalnych bóstw. @PZbudowanie tak wspaniałego miasta wymagać będzie wiele gotówki. Znajdziesz tu wielkie pokłady złota, a jego wydobycie niech będzie twym nadrzędnym celem."
        }
    }
    message_mission_buto_2 {
        id: 402,
        type: 3,
        size [40, 30]
        title {
            text: "Buto",

        }
        content {
            text: "Arystokracja miasta Thinis walczyć będzie pod przywództwem jednego władcy. Aby pomóc jej w tym dziele powinieneś założyć osadę w mieście Buto, w wilgotnej delcie Dolnego Egiptu, tym samym rozszerzając swe wpływy na kolejne obszary wzdłuż Nilu. Aby zapewnić pożywienie ludności większej od wioski musisz nauczyć się uprawiać rolę. @PRolnicy egipscy zaczęli wykorzystywać bogate, żyzne osady naniesione przez Nil w czasie powodzi. Rzeka może jednak okazać się niebezpieczna. Czyhają tu na ciebie krokodyle, hipopotamy i komary roznoszące malarię."
        }
    }
    message_mission_hierakonpolis {
        id: 403,
        type: 3,
        size [40, 30]
        title {
            text: "Hierakonpolis",

        }
        subtitle {
            text: "Pierwszy Faraon",

        }
        content {
            text: "Podczas gdy ludzie żyjący wzdłuż Nilu muszą się zmagać z surowymi warunkami, lokalny król Narmer rośnie w siłę. Chociaż jest zwierzchnikiem większości kraju, pełne połączenie bliźniaczych królestw jest jeszcze dalekie. Aby uczcić jego dojście do władzy, Narmer pragnie by twoja rodzina ustanowiła nową osadę w Hierakonpolis i rządziła nim. Miasto będzie miało wiele świątyń poświęconych różnym bóstwom Egiptu i mnóstwo miejsc rozrywki."
        }
    }
    message_mission_memphis {
        id: 404,
        type: 3,
        size [40, 30]
        title {
            text: "Memfis",

        }
        subtitle {
            text: "Założenie stolicy",

        }
        content {
            text: "Po długich zmaganiach, król Hor-Aha zdołał zjednoczyć dwa królestwa Górnego i Dolnego Egiptu i ogłosił się Faraonem całego kraju! Na znak swego absolutnego panowania jego pierwsza dynastia rozkazała założyć miasto - stolicę w Memfis; z niej będzie Hor-Aha władał państwem. W podziękowaniu za wieloletnią lojalność twej rodziny, Faraon wybrał ciebie na architekta tego wspaniałego miasta. Ponieważ stolica jest symbolem naszego Królestwa, jej mieszkańcy powinni rozkoszować się życiem w tym mieście, życiem jakiego nie zazna nikt inny. Aby to osiągnąć będziesz musiał handlować z innymi osadami aby zapewnić swym mieszkańcom wysoki poziom edukacji. Musisz także zbudować grobowiec - mastabę - dla arystokracji."
        }
    }
    message_mission_timna {
        id: 405,
        type: 3,
        size [40, 30]
        title {
            text: "Timna"
        }
        subtitle {
            text: "Wyprawa do Synaju"
        }
        content {
            text: "Nowy Faraon, Den, objął tron egipski. Jest zaniepokojony, gdyż wrogowie zaczęli zagrażać naszym granicom, a kraj nie posiada zapasów ani źródeł cennej miedzi, która jest niezbędna do wyrobu broni na wyposażenie naszych wojsk. Faraon Den rozkazał wysłanie ekspedycji w poszukiwaniu miedzi na teren nieprzyjaznej krainy Synaj, poza naszymi granicami, głęboko na terytorium Beduinów. Kraina zwana Timna jest bogata w złoto i miedź, jak również w złoża turkusa i kamieni szlachetnych. Jednak oprócz tych bogactw nie ma w niej nic. Warunki będą ciężkie i będziesz musiał sprowadzić wiele prowiantu i płótna z Egiptu. Faraon będzie się domagał częstych dostaw z Synaju i będzie cię prosił o pieniądze, miedź, kamienie szlachetne i broń. Możesz wykorzystać nadwyżki tych towarów aby wesprzeć ekspedycję. Bądź zawsze czujny, ponieważ Beduini z Synaju są walecznymi wrogami i nie pozwolą przybyszom na okupowanie swych terenów, a co dopiero na plądrowanie bogactw. @PAby ulżyć swym ludziom w tej ekspedycji, zbuduj pawilon na ruchliwym skrzyżowaniu. Twoi mieszkańcy znajdą tam chwilę wytchnienia przy scenie z żonglerami i muzyką, a jeśli zbudujesz szkołę tańca, przed gawiedzią wystąpią tancerze. "
        }
    }
    message_mission_apollinopolis {
        id: 406,
        type: 3,
        size [40, 30]
        title {
            text: "Apollinopolis"
        }
        subtitle {
            text: "Flota morska Faraona",
        }
        content {
            text: "Egipskie oddziały wojskowe są teraz niezrównane w świecie ale nowy Faraon z drugiej dynastii Khasekhemwy właśnie żąda silnej floty morskiej stacjonującej w Apollinopolis. Aby panować nad dalekimi morzami wystarczy nam flota okrętów wojennych, ale są problemy z drewnem, gdyż z powodu klimatu lasy nie rosną tak gęsto. Importowany cedr z Byblos, które jest położone na północny wschodzie Libanu drogo będzie kosztować ale eksport naszego papirusu zrównoważy wydatki."
        }
    }
    message_mission_abydos {
        id: 407,
        type: 3,
        size [40, 30]
        title {
            text: "Abydos",
        }
        subtitle {
            text: "Wyzwanie morza",

        }
        content {
            text: "Abydos - miejsce pochówku naszych przodków, z biegiem lat zmienił się w rozciągniętą nekropolię świętych grobów. Obecnie wiele znaczących ludzi życzy sobie być pochowanym w tym miejscu wiecznego spokoju. Khasekhemwy - faraon z drugiej dynastii zlecił budowę trzech (jednej większej i dwóch mniejszych) świętych mastab - grobowców dla miejscowej arystokracji, aby w ten sposób ją uhonorować. @L@LFaraon zarządził również budowę silnej floty okrętów bojowych w  Apollinopolis jeśli chcemy aby nasze brzegi morskie pozostały bezpieczne. To nie będzie łatwe zadanie ponieważ są problemy z drewnem, które z powodu naszego klimatu trzeba importować. Cedr z Byblos, miasta położonego na północnym wschodzie Libanu drogo kosztuje, ale eksport naszego papirusu zrównoważy wydatki."
        }
    }
    message_mission_selima {
        id: 408,
        type: 3,
        size [40, 30]
        title {
            text: "Selima",

        }
        subtitle {
            text: "Droga do Afryki",

        }
        content {
            text: "@PNowy Faraon, Nebka, został wyniesiony na tron, dając początek nowej, trzeciej dynastii władców Egiptu. Nebka wprowadził wielkie zmiany w administracji państwa, rozkazując podzielenie królestwa na dystrykty lub nomy, z których każdy będzie zarządzany przez lokalnego władcę, zwanego nomarchą. Chociaż ten system może wydawać się dość sztywny, pod władzą nowego faraona Egipt rozrósł się i wzbogacił, osiągnął wiele w sztuce i architekturze.  @L@PKarawany kupieckie podróżujące od oazy do oazy z serca Afryki zaczęły dostarczać do Egiptu wiele rzadkich, egzotycznych towarów. Niestety, karawany te są częstym celem ataków wojowników z Libii, a także Beduinów ze Wschodniej Pustyni. Aby zabezpieczyć szlaki handlowe, Faraon Nebka chce byś ustanowił posterunek w Oazie Selima, która jest osią handlu, lecz leży daleko poza naszymi granicami.   @L@PZnajdziesz tam sporo drewna, ze sprzedaży którego możesz zarobić wystarczająco dużo pieniędzy na założenie swego przyczółku. Aby kuć broń, powinieneś pozyskać miedź z nowo założonych kopalni w Timna, w Synaju. @L@PGdy uda ci się założyć osadę, będzie ona ważnym źródłem hebanu dla wszystkich miast naszego królestwa."
        }
    }
    message_mission_elephantine {
        id: 409,
        type: 3,
        size [40, 30]
        title {
            text: "Elefantyna",

        }
        subtitle {
            text: "Granica z Nubią",

        }
        content {
            text: "@PNowy Faraon, Nebka, został wyniesiony na tron, dając początek nowej, trzeciej dynastii władców Egiptu. Nebka wprowadził wielkie zmiany w administracji państwa, rozkazując podzielenie królestwa na dystrykty lub nomy, z których każdy będzie zarządzany przez lokalnego władcę, zwanego nomarchą. Chociaż ten system może wydawać się dość sztywny, pod władzą nowego faraona Egipt rozrósł się i wzbogacił, osiągnął wiele w sztuce i architekturze. @PFaraon chce poszerzyć granice państwa o nowe terytoria na południe, w kierunku Nubii. Chce założyć miasto na pierwszej katarakcie Nilu, na wyspie Elefantynie, gdzie możemy wykorzystać bogate złoża kamienia szlachetnych i piaskowca.   @PRozrastająca się nekropolia Abydos potrzebuje tych surowców do budowy coraz bardziej wymyślnych grobowców dla arystokracji. Stolica Memfis będzie potrzebowała cegieł do budowy, a Faraon Nebka z pewnością zgodzi się na ich import. @PFaraon rozkazał również aby jeden z twych ludzi założył wojskową fortecę w Oazie Selima aby chronić karawany przed atakami wrogich oddziałów. Gdy zostanie to wykonane, przyczółek w Selimie będzie źródłem dostaw heban - wysoko cenionego towaru luksusowego."
        }
    }
    message_mission_saqqara {
        id: 410,
        type: 3,
        size [40, 30]
        title {
            text: "Saqqara",

        }
        subtitle {
            text: "Pierwsza piramida",

        }
        content {
            text: "Wstąpienie faraona Djosera na tron Egipski zapoczątkowało nową erę myśli, nauki i sztuki. W Saqqarze ma powstać cmentarz królewski, który posłuży jako miejsce wiecznego spoczynku takim możnym jak Hezyre i Khabausokar, zaufanym faraona. @PJednak miejsce to będzie znane z jeszcze jednego powodu: budynku, jakiego jeszcze świat nie widział. Ja, królewski wezyr Imhotep, zaprojektowałem nowy grób dla swego pana, inny niż mastaby wcześniejszych władców. Ten grobowiec będzie rósł do nieba, tak jakby był złożony z kilku mastab, jedna na drugiej. Ta schodkowa piramida zbudowana będzie w całości z kamienia, który wytrzyma tysiące lat. Głęboko w sercu piramidy, sarkofag z granitu będzie łożem, w którym faraon spocznie na wieki. @PKapłani w nekropolii Abydos do perfekcji opanowali sztukę używania płótna przy balsamowaniu zmarłych, tym samym otwierając drogę do wiecznego życia wielu Egipcjanom.  @PNasza placówka handlowa w Oazie Selima bujnie się rozwija i z niej możesz sprowadzać heban.  @PFaraon powierzył ci masę pieniędzy abyś rozpoczął ten projekt. Nie zawiedź go."
        }
    }
    message_mission_serabit_khadim {
        id: 411,
        type: 3,
        size [40, 30]
        title {
            text: "Serabit Khadim",

        }
        subtitle {
            text: "Beduini ze wschodu",

        }
        content {
            text: "Tak jak Den przed nim, Faraon Huni rozkazał wysłanie wyprawy na nieprzyjazne tereny Synaju aby zdobyć turkus i miedź. Chce abyś to ty poprowadził ekspedycję w miejsce zwane Serabit Khadim, gdzie zachowały się jeszcze budynki wcześniejszej wyprawy. Nie wiemy nic o ich obecnym stanie, ale możliwe że wciąż mogą one być schronieniem dla twych ludzi.   @PBądź świadom, że ostatnia wysłana tam ekspedycja nigdy nie powróciła. Następna również nie. Tym niemniej, jeśli mamy uzbroić nasze wojska, potrzebujemy miedzi, której brakuje w naszym królestwie. @PPrzygotuj się na ciągłe ataki Beduinów z pustyni Synaju i ze strony Kanaenejczyków. Zdobądź drogie surowce i spełnij żądania faraona. Możesz zatrudnić jubilerów do obróbki nadwyżki kamieni szlachetnych i obdarzyć nimi swe wojska."
        }
    }
    message_mission_meidum {
        id: 412,
        type: 3,
        size [40, 30]
        title {
            text: "Meidum",

        }
        subtitle {
            text: "Królewska Nekropolia",

        }
        content {
            text: "Faraon Huni chciałby spędzić życie wieczne w piramidzie schodkowej, podobnie jak jego ojciec Djoser. Chce być otoczony przez grobowce możnych i wybrał Meidum, w Dolnym Egipcie, na miejsce swej królewskiej nekropolii.   @PJako oznakę uznania dla twego rodu, oraz za usługi i chwałę, którą przysporzyłeś mu splendoru, pozwolił i tobie, i twej rodzinie znaleźć miejsce we własnym grobowcu w Meidum. @PAby zapewnić sobie pamięć przyszłych pokoleń i by mądrość Egiptu przetrwała przez wieki, Faraon Huni nakazuje zbudowanie biblioteki królewskiej. Wypełniona zwojami papirusu będzie szerzyć oświatę wśród możnych egipskich.  @PFaraon wysłał jednego ze swych zauszników do Serabit Khadim, w nieprzyjazne rejony Synaju, aby ten nabył turkus. Jeśli wyprawa się powiedzie, będziesz mógł importować kamienie szlachetne. Jubilerzy używają tych kamieni do wyrobów jubilerskich, jakże poszukiwanego towaru przez twych poddanych. @PNiegdyś pełne gwaru miasto Behdet chyli się ku ruinie i nie eksportuje już żadnych wyrobów, z których kiedyś słynęło."
        }
    }
    message_mission_buhen {
        id: 413,
        type: 3,
        size [40, 30]
        title {
            text: "Buhen",

        }
        subtitle {
            text: "Ekspansja na tereny Nubii",

        }
        content {
            text: "Jednym z najznamienitszych faraonów rządzących Egiptem był Snofru. Dążył on do poszerzenia terytorium państwa o sąsiednie ziemie położone na południu. Kazał zaatakować Nubię i ustanowić fort w mieście Buhen, obok drugiej katarakty Nilu. Tam też musisz wznieść granitowy obelisk, który zaznaczy nowe granice. @PW Buhen napotkasz na ostry opór ze strony nubijskich wojowników. Pomimo tego, że walczą oni na śmierć i życie, masz szansę pokonać wroga, gdyż Twoi żołnierze pochodzą z najlepszych akademii. Co więcej, Twe wojska potrafią budować świetne struktury obronne. Wieże i bramy wjazdowe okażą się kluczem do zwycięstwa. Jeśli zajdzie taka potrzeba statki pomogą Ci w transporcie wojska.  @PNa północy nawiązaliśmy kontakty z Enkomi, ludem z Cypru. Ich ziemie obfitują w miedź, którą chcemy zakupić. Jednak dzięki niedawno założonym egipskim kopalniom w Serabit Khadim, na ziemiach Siani, możemy zaopatrzyć nasz kraj w miedź dużo taniej. Dostawy z Serabit Khadim są nieregularne z powodu ciągłych ataków ze strony Beduinów i Kanaenejczyków i nie jesteśmy pewni, czy nasze wojska tam się utrzymają.  @PMiejsce pochówku Faraona jest konstruowane obecnie w Dahshur. Powinieneś czasami wysłać tam transport piaskowca, aby wesprzeć ten wielki projekt."
        }
    }
    message_mission_south_dahshur {
        id: 414,
        type: 3,
        size [40, 30]
        title {
            text: "Południowy Dahshur",

        }
        subtitle {
            text: "Snofru, Zgięta Piramida",

        }
        content {
            text: "Jednym z najznamienitszych faraonów rządzących Egiptem był Snofru. Jego architekci skonstruowali piramidę jeszcze bardziej wymyślną, niż Piramida Huni. Faraon chce obejrzeć plac budowy. Będziesz musiał założyć sporą osadę na południe od Dahshur, gdzie ma stanąć Zgięta Piramida. Miasto będzie mogło wtedy dostarczyć dość siły roboczej na budowę. @PZgięta Piramida ma posiadać kamienny trzon, a z wierzchu ma być wyłożona świecącym w pustynnym słońcu piaskowcem. Wystarczającą ilość piaskowca znajdziesz w Dahshur, ale musisz sprowadzić więcej kamienia. @PFaraon chce przesunąć nasze granice dalej na południe i w tym celu wysłał wojska do Nubii, aby zbudowały fort w Buhen, obok drugiej katarakty Nilu.  @PNa północy nawiązaliśmy kontakty z Enkomi, ludem z Cypru. Ich ziemie obfitują w miedź, którą chcemy zakupić. Jednak dzięki niedawno założonym egipskim kopalniom w Serabit Khadim, na ziemiach Siani, możemy zaopatrzyć nasz kraj w miedź dużo taniej. Dostawy z Serabit Khadim są nieregularne z powodu ciągłych ataków ze strony Beduinów i Kaanejczyków i nie jesteśmy pewni, czy nasze wojska tam się utrzymają.  @PMiejsce pochówku Faraona jest konstruowane obecnie w Dahshur. Powinieneś czasami wysłać tam transport piaskowca, aby wesprzeć ten wielki projekt. "
        }
    }
    message_mission_north_dahshur {
        id: 415,
        type: 3,
        size [40, 30]
        title {
            text: "Północny Dahshur",

        }
        subtitle {
            text: "Prawdziwa Piramida",

        }
        content {
            text: "@PFaraon Snofru wprowadził ład i porządek w państwie, które rozwija się znakomicie pod jego mądrym panowaniem. Snofru chce rozpocząć budowę piramidy w Dahshur, jeszcze bardziej ambitnej niż Zgięta Piramida, która została już ukończona. Królewscy architekci, mierniczy i inżynierowie są przekonani, że mogą zbudować obelisk, który będzie wspinał się prostą krawędzią w górę i łączył z trzema wierzchołkami idealnych trójkątów. Jeśli to się powiedzie, będzie to pierwsza prawdziwa Piramida!    @PŻona Faraona, Królowa Hetehptutajs, urodziła mu niedawno syna 'Khufu'. Ludzie już teraz boją się dnia, kiedy zacznie im przewodzić, gdyż Horus zapowiedział, iż nie będzie on tak litościwym panem jak jego ojciec i choć doprowadzi państwo do chwały, będzie tyranem. @PMusisz pozyskiwać drewno z Byblos, ponieważ Twoi stolarze potrzebować go będą do budowy ramp, aby dotrzeć do szczytu piramidy."
        }
    }
    message_mission_dendera {
        id: 416,
        type: 3,
        size [40, 30]
        title {
            text: "Iunet",

        }
        subtitle {
            text: "Obrona Egiptu",

        }
        content {
            text: "@PFaraon Khufu objął tron i tak jak przepowiedział Horus i Ra, ludzie zaczęli odczuwać jego twardą rękę. @PKhufu rozkazał królewskiemu gubernatorowi wysłać wojska do Iunet, by bronić ziem najechanych przez Kuszytów. Iunet może się wyżywić dzięki rybołówstwu, ale jeśli wróg zaatakuje od strony wody, może odciąć miasto od żywności. Musisz więc wysłać flotę do ochrony brzegów. Dostarczone przez Ciebie bydło może okazać się jedynym pożywieniem obrońców, chociaż stada wymagają słomy, a trudno jest tam uprawiać zboża. Powinieneś zobaczyć przyjrzeć się innym osadom handlującym słomą, bo będziesz jej potrzebował do wypalania cegieł na grobowce. @PByblos w Libanie, kraina cedrów, zaczęło handlować z wielkimi imperiami wschodu - Assyrią, Ur i Mezopotamią, położonymi pomiędzy rzekami Tygrysem i Eufratem. Handlując luksusowymi towarami Iunet będzie się szybko rozwijało. @PW stolicy Egipcjanie oddają się namiętnie grze w senet. Zbierają się oni w karczmach i przy kuflu piwa topią smutki i żale wywołane tyranią Khufu. @PFaraon rozkazał wykopanie licznych kamieniołomów w okolicach An, w Delcie, aby wydobywać zapasy białego piaskowca. Tylko bogowie znają jego zamiary. Mówi się, że planuje on olbrzymią budowlę na nizinie koło Rostji, która ma przyćmić dokonania jego ojca, dobrego i mądrego Snofru."
        }
    }
    message_mission_heliopolis {
        id: 417,
        type: 3,
        size [40, 30]
        title {
            text: "Heliopolis",

        }
        subtitle {
            text: "Kość słoniowa ze wschodu",

        }
        content {
            text: "@PFaraon Khufu objął tron i zgodnie z przepowiednią Horusa i Ra, ludzie zaczęli odczuwać jego twardą rękę. @PFaraon rozkazał wykopanie licznych kamieniołomów w okolicach An, w Delcie, aby wydobywać zapasy białego piaskowca. Tylko bogowie znają jego zamiary. Mówi się, że planuje on olbrzymią budowlę na nizinie koło Rostji, która ma przyćmić dokonania jego ojca, dobrego i mądrego Snofru.  @PByblos w Libanie, kraina cedrów, zaczęło handlować z wielkimi imperiami wschodu - Assyrią, Ur i Mezopotamią, położonymi pomiędzy rzekami Tygrysem i Eufratem. Handlując luksusowymi towarami Iunet będzie się szybko rozwijało. @PKhufu rozkazał królewskiemu gubernatorowi wysłać tam wojska, by bronić ziem najechanych przez Kuszytów. Iunet może się wyżywić dzięki rybołówstwu, ale jeśli wróg zaatakuje od strony wody, może odciąć miasto od żywności. Musisz więc wysłać flotę do ochrony brzegów. @PW stolicy Egipcjanie oddają się namiętnie grze w senet. Zbierają się oni w karczmach i przy kuflu piwa topią smutki i żale wywołane tyranią Khufu."
        }
    }
    message_mission_giza {
        id: 418,
        type: 3,
        size [40, 30]
        title {
            text: "Rostja",

        }
        subtitle {
            text: "Wielka piramida i Sfinks",

        }
        content {
            text: "Faraon Khufu ujawnił swoje plany, a ludzi ogarnął strach. Faraon przeklina i błogosławi twoją rodzinę, przez co mianowano cię nomarchą i powierzono budowę największego dotychczasowego projektu, który ma przyćmić wszystkie poprzednie.   @PFaraon chce spocząć wśród wielkiego kompleksu piramid na nizinie obok miasta Rostja. Jego sarkofagi mają być wykonane z litego granitu, a barka z drogocennego libańskiego cedru. Obok piramidy faraona ma powstać mniejsza, dla Khafry - jego syna, który dorównuje mu bezwzględnością, lecz nie umysłem. Khafra również żąda, by jego oblicze było uwiecznione w skale wykutej na podobieństwo sfinksa, o ciele lwa i obliczu człowieka. @PAby móc prowadzić prace budowlane zakrojone na tak szeroką skalę musisz założyć osadę w Rostji. Chociaż będzie to wielkie wyzwanie, a warunki skrajne, Twoim jedynym celem jest doprowadzenie projektu do końca. @PZostanie Ci dostarczony biały piaskowiec, lecz w niewystarczającej ilości. Resztę musisz dokupić z własnych funduszy. @Pfaraon powierza Ci jednego ze swych królewskich nomarchów i te trzy zadania. Musisz wykazać się wielkim poświęceniem i osiągnąć sukces... nie zważając na koszta."
        }
    }
    message_mission_bahariya_oasis {
        id: 419,
        type: 3,
        size [40, 30]
        title {
            text: "Oaza Bahariya",

        }
        subtitle {
            text: "Zachodnia Pustynia",

        }
        content {
            text: "@PRządy Khufu i Khafra dobiegły końca, a wraz z nimi skończyła się czwarta dynastia. Khentkaues, daleka krewna rodziny wydała na świat Faraona Userkafa, tak więc linia królewska nie została przerwana. Wraz z Userkafem zaczyna się piąta dynastia, która przyniosła wiele zmian.   @PUserkaf zdecentralizował władzę i zagwarantował większą swobodę lokalnym państewkom. Nomarchowie mogli sami prowadzić swą politykę. Faraon nie budował sobie wielkiego grobowca, miał bowiem inne plany względem Ciebie. @PBoskim opiekunem faraona jest Ra, bóg Słońca i królestwa. Nowy Faraon chciał ogłosić jego władzę w całym królestwie. Wiele Świątyń Słońca już od dawna znaczyło krajobraz Egipski, ale Faraon postanowił rozszerzyć wpływy Ra na całe państwo. @PChcąc wykonać jego rozkaz musisz budować ufortyfikowane siedliska w Oazie Bahariya, daleko na Zachodniej Pustyni. Używaj wody roztropnie, bo jest ona poszukiwana przez wszelkie żyjące na pustyni stworzenia. Strzeż się również przed atakami wojowników libijskich i Beduinów. Ufortyfikuj się dobrze i użyj do tego wszelkich dostępnych surowców."
        }
    }
    message_mission_abusir {
        id: 420,
        type: 3,
        size [40, 30]
        title {
            text: "Djedu",

        }
        subtitle {
            text: "Świątynia Słońca",

        }
        content {
            text: "@PRządy Khufu i Khafra dobiegły końca, a wraz z nimi skończyła się czwarta dynastia. Khentkaues, daleka krewna rodziny wydała na świat Faraona Userkafa, tak więc linia królewska nie została przerwana. Wraz z Userkafem zaczyna się piąta dynastia, która przyniosła wiele zmian.   @PUserkaf zdecentralizował władzę i zagwarantował większą swobodę lokalnym państewkom. Nomarchowie mogą sami prowadzić swą politykę. Faraon nie buduje sobie wielkiego grobowca, ma bowiem względem Ciebie inne plany. @PBoskim opiekunem faraona jest Ra, bóg Słońca i królestwa. Nowy Faraon zamierza ogłosić jego władzę w całym królestwie. Wiele Świątyń Słońca już od dawna znaczyło krajobraz egipski, ale Faraon postanowił rozszerzyć wpływy Ra na całe państwo. @PJak większość Delt, Djedu jest bogata w ryby, ale nie posiada zbyt wielu surowców. Piaskowiec będziesz musiał sprowadzać z kamieniołomów w An.  @PNajpierw musisz oczyścić i wyrównać ziemię pod Świątynię Słońca. Upewnij się, że starczy Ci drogocennego drewna. Behdet i Abjedu potrzebują zawsze ogromnych ilości drewna i dziczyzny, więc handel z nimi powinien pomóc sfinansować koszty budowli."
        }
    }
    message_mission_dunqul {
        id: 421,
        type: 3,
        size [40, 30]
        title {
            text: "Dunqul",

        }
        subtitle {
            text: "Zagrożenie ze strony Kushitów",

        }
        content {
            text: "@PPepi objął tron i nagrodził Twoją rodzinę tytułem kanclerzy. Jego 94-letnie panowanie było najdłuższym w całej znanej nam historii, ale miało też swoją cenę. Władza centralna wciąż słabła, a lokalni przywódcy stawali się coraz silniejsi. Zbiory w pewnych rejonach okazały się dużo mniejsze, niż oczekiwano, a niektóre obszary zagrożone są głodem. Niegdyś piękne miasto Men-nefer chyli się ku upadkowi. Mędrcy mówią, że nadciągają ciężkie czasy. @PSilni sąsiedzi szykują się do ataku na Egipt i chcą wykorzystać jego słabość. Przyczółek w Buhen jest otoczony przez żołnierzy Kuszytów wysłanych z Kermy, największego nieegipskiego miasta w Afryce. Kuszyci żądają hołdu, a najmniejsza prowokacja może spowodować ich atak. Nubia też chce wypowiedzieć wojnę i odzyskać utracone niegdyś ziemie.  @PJeśli Egipt ma przetrwać, musisz zrobić wszystko co w Twojej mocy, aby utrzymać szlaki handlowe i aby towary mogły napływać do Egiptu. Utrzymaj przyczółek w Selimie. Pepi, który przygotowuje się już na opuszczenie świata żywych żąda kamienia na budowę piramidy, a inne miasta, którym brak żywności oglądają się w Twoją stronę. @PUżywaj z rozwagą swych surowców. W oazach występuje cenne drewno, ale niektóre lasy muszą zostać wycięte dla uzyskania dostępu do wody.."
        }
    }
    message_mission_dakhla {
        id: 422,
        type: 3,
        size [40, 30]
        title {
            text: "Dakhla",

        }
        subtitle {
            text: "Szlak karawan",

        }
        content {
            text: "@PPepi objął tron i nagrodził Twoją rodzinę tytułem kanclerzy. Jego 94-letnie panowanie było najdłuższym w całej znanej nam historii, ale miało też swoją cenę. Władza centralna wciąż słabła, a lokalni przywódcy stawali się coraz silniejsi. Zbiory w pewnych rejonach okazały się dużo mniejsze, niż oczekiwano, a niektóre obszary zagrożone są głodem. Niegdyś piękne miasto Men-nefer chyli się ku upadkowi. Mędrcy mówią, że nadciągają ciężkie czasy. @PSilni sąsiedzi szykują się do ataku na Egipt i chcą wykorzystać jego słabość. Przyczółek w Buhen jest otoczony przez żołnierzy Kuszytów wysłanych z Kermy, największego nieegipskiego miasta w Afryce. Kuszyci żądają hołdu, a najmniejsza prowokacja może spowodować ich atak. Nubia też chce wypowiedzieć wojnę i odzyskać utracone niegdyś ziemie.  @PJeśli Egipt ma przetrwać, musisz zrobić wszystko co w Twojej mocy, aby utrzymać szlaki handlowe i aby towary mogły napływać do Egiptu. Utrzymaj przyczółek w Selimie. Pepi, który przygotowuje się już na opuszczenie świata żywych żąda kamienia na budowę piramidy, a inne miasta, którym brak żywności oglądają się w Twoją stronę. @PUżywaj z rozwagą swych surowców. W oazach występuje cenne drewno, ale niektóre lasy muszą zostać wycięte dla uzyskania dostępu do wody.."
        }
    }
    message_mission_thinis {
        id: 423,
        type: 3,
        size [40, 30]
        title {
            text: "Thinis",

        }
        subtitle {
            text: "Wojna domowa",

        }
        content {
            text: "@PDawne czasy minęły bezpowrotnie, a ludzie obawiają się, że Egipt już nigdy nie odzyska swej świetności. Ozyrys odwrócił się od swych ludzi - mizerne wylewy nie zapewniły plonów, a ludzie głodują. Niegdyś niekwestionowana władza faraonów teraz została zastąpiona przez lokalnych przywódców, dbających jedynie o swe interesy. @PDwie rodziny szlacheckie podźwignęły się z chaosu i starają się odzyskać kontrolę nad państwem. Henen-nesw żąda osadzenia go na tronie i uznania prawowitym spadkobiercą rodu. Jest okrutny i nie dąży do ulżenia doli swych poddanych. Na południu, w mieście Waset, powstała rodzina z domu Inyotef. Chcą oni zjednoczyć południe, a Henen-nesw wciąga ród Waset w bratobójczą wojnę domową o kontrolę nad Egiptem. @POkazując swą łaskę Inyotefs powierzył Ci jedno z najstarszych miast w Egipcie- Thinis. W zawierusze wojennej przetrwały jedynie dwa budynki: świątynia Ozyrysa i rezydencja. Inyotefs zarządził, że jeśli budynki te zostaną zniszczone, nie przekaże na ich odbudowę żadnych środków. Władcy Waset rozważają odbudowę Thinis i chcą przeznaczyć na to środki, nawet w tak ciężkich czasach. Przywróć dawny blask miastu Thinis oraz zbierz flotę, by broniła je przed najazdem rodu Henen-nesw i miast Sauty, Nekhen i Khmun. Strzeż się władców Henen-nesw: domagają się od Ciebie złożenia hołdu, aby sprawdzić Twą lojalność. Również uważaj na Nubijczyków, którzy staja często po stronie tego, kto im więcej zapłaci i chętnie skorzystają ze słabości Egiptu."
        }
    }
    message_mission_thebes {
        id: 424,
        type: 3,
        size [40, 30]
        title {
            text: "Waset",

        }
        subtitle {
            text: "Wojna domowa",

        }
        content {
            text: "@PDawne czasy minęły bezpowrotnie, a ludzie obawiają się, że Egipt już nigdy nie odzyska swej świetności. Ozyrys odwrócił się od swych ludzi - mizerne wylewy nie zapewniły plonów, a ludzie głodują. Niegdyś niekwestionowana władza faraonów teraz została zastąpiona przez lokalnych przywódców, dbających jedynie o swe interesy. @PDwie rodziny szlacheckie podźwignęły się z chaosu i starają się odzyskać kontrolę nad państwem. Henen-nesw żąda osadzenia go na tronie i uznania prawowitym spadkobiercą rodu. Jest okrutny i nie dąży do ulżenia doli swych poddanych. Na południu, w mieście Waset, powstała rodzina z domu Inyotef. Chcą oni zjednoczyć południe, a Henen-nesw wciąga ród Waset w bratobójczą wojnę domową o kontrolę nad Egiptem. @POkazując swą łaskę Inyotefs powierzył Ci jedno z najstarszych miast w Egipcie- Thinis. W zawierusze wojennej przetrwały jedynie dwa budynki: świątynia Ozyrysa i rezydencja. Inyotefs zarządził, że jeśli budynki te zostaną zniszczone, nie przekaże na ich odbudowę żadnych środków. Władcy Waset rozważają odbudowę Thinis i chcą przeznaczyć na to środki, nawet w tak ciężkich czasach. Przywróć dawny blask miastu Thinis i zbierz flotę, by broniła je przed najazdem rodu Henen-nesw i miast Sauty, Nekhen i Khmun. Strzeż się władców Henen-nesw: domagają się od Ciebie złożenia hołdu, aby sprawdzić Twą lojalność. Również uważaj na Nubijczyków, którzy staja często po stronie tego, kto im więcej zapłaci i chętnie skorzystają ze słabości Egiptu."
        }
    }
    message_mission_coptos {
        id: 425,
        type: 3,
        size [40, 30]
        title {
            text: "Kebet",

        }
        subtitle {
            text: "Zjednoczenie",

        }
        content {
            text: "@PDokonania Twojego rodu podczas wojny domowej zostały zauważone. Ja, Faraon Mentuhotep, mianuję Ciebie i twą rodzinę wezyrami. Nie ma nikogo w Egipcie, komu ufałbym bardziej niż tobie. Teraz, gdy królestwa Górnego i Dolnego Egiptu są zjednoczone, a stolica Waset rozwija się, Potrzebuję twej pomocy w rządzeniu Królestwem. @PZjednoczony Egipt może być miejscem waśni i potyczek wielu sfer o różnych interesach, zwłaszcza na obszarach lojalnych niegdyś Henen-neswowi. Aby pomóc umocnić kraj, chcę byś odbudował i bronił miasto Kebet. Kebet powinno być wspaniałym miastem, które pokaże mieszkańcom królestwa co można osiągnąć w czasach mego panowania. Miasto jest narażone na częste ataki lojalistów z Khmun,  musisz zapewnić mu więc ochronę."
        }
    }
    message_mission_beni_hasan {
        id: 426,
        type: 3,
        size [40, 30]
        title {
            text: "Menat Khufu",

        }
        subtitle {
            text: "Zjednoczenie",

        }
        content {
            text: "@POsiągnięcia twojej rodziny w czasie wojny domowej zostały zauważone. Ja, Faraon Mentuhotep, nagradzam cię tytułem wielkiego wezyra.  Nikomu nie ufam bardziej niż tobie. Teraz, gdy oba Królestwa są zjednoczone, a stolica w Waset rozwija się, potrzebuję cię byś umocnił moją pozycję w całym kraju.  @PEgipt jest wciąż narażony na wewnętrzne niepokoje, zwłaszcza na obszarach wiernych niegdyś władcom Henen-nesw. Aby pomóc umocnić mą władzę w całym królestwie, pragnę byś odbudował i bronił miasta Menat Khufu, które jakże ucierpiało podczas wojny domowej. Menat Khufu niech będzie miastem wielkim i pięknym, przypominającym obywatelom Egiptu o mej potędze.   @PPGłód nadal prześladuje kraj, dlatego otrzymasz wiele próśb o pomoc żywnościową. Odpowiedz szybko na te rozdzierające serce wołania, żeby Egipt poznał moją łaskawość i oddanie mojego najwierniejszego ministra.  @PMam jeszcze jedną prośbę: wybuduj ceglaną piramidę pokrytą jasnym wapieniem w której będę spoczywał na wieki. Dodatkowo, postaw granitowy obelisk który będzie świadczył o wszystkim co zrobiłem dla tego kraju w moim życiu. @PWiem, że proszę o wiele, ale wiem również, że jesteś jedyną osobą, która może sprostać temu wyzwaniu."
        }
    }
    message_mission_itjtawy {
        id: 427,
        type: 3,
        size [40, 30]
        title {
            text: "Itjtawy",

        }
        subtitle {
            text: "Nowa stolica",

        }
        content {
            text: "@PO wielki Faraonie, ulubieńcu Ra, jakże musisz być szczęśliwy. Twoje dojście do tronu to szczyt marzeń! Wraz z objęciem władzy przez twoją rodzinę, Egipt może się odrodzić i będzie można zapomnieć o okropnościach wojny domowej @PNa dobry początek powinieneś wybudować nową, wspaniałą stolicę. Itjawy, bogata w surowce naturalne, znakomicie się do tego nadaje. Korzystając z bogactw tej krainy możesz zbudować miasto godne męstwa i oddania twego rodu. @PAby nie dopuścić by czyny twojej wielkiej dynastii poszły w zapomnienie, wybuduj dwie piramidy dla siebie i twojej rodziny, i strasznego sfinksa, który będzie sprawował wartę nad twym grobem. Rodzina tak bohaterska właśnie na to zasługuje. @PPamiętaj, że niektórzy obywatele kwestionują legalność twej władzy. Wielu nadal odczuwa skutki głodu i rozpuszcza pogłoski, że przywłaszczyłeś sobie tron. Ulżyj im w ich kłopotach, pomóż odbudować domy, a zaskarbisz sobie ich wierność. Pomóż im jak tylko możesz najlepiej, aby nie wystąpili zbrojnie przeciw tobie."
        }
    }
    message_mission_mirgissa {
        id: 428,
        type: 3,
        size [40, 30]
        title {
            text: "Iken",

        }
        subtitle {
            text: "Do Nubii",

        }
        content {
            text: "@PKiedy już zjednoczyłeś Egipt, twój dwór i ja, zaufany minister, radzimy Ci abyś poszerzył nasze granice dalej na południe. Suche koryto w Allaqui obfituje w złoto, a potężne miasto i twoja rezydencja z pewnością powstrzymają Nubijczyków przed atakiem. Uważaj jednak na Kuszytów. Są oni groźniejszym przeciwnikiem niż Nubijczycy i użyją swych szabli i szpad abyś tylko wycofał się z ich królestwa.  @PBy dać wyraz twej obecności w Nubii wybuduj wielki obelisk, który będzie świadczyć o potędze Egiptu. Będzie symbolizować korzyści jakie przyniesie Nubijczykom egipskie zwierzchnictwo i przypomni im o twojej obecności.    @PW czasie gdy pochłaniają cię sprawy Iken nie zapominaj o swym zamiarze budowy portu na Morzu Czerwonym w Sawu. Sawu potrzebuje pomocy Faraona i nie zawaha się o nią poprosić. Kiedy już się rozwinie, będzie dostarczać miedź z której wykuwa się broń."
        }
    }
    message_mission_mersa_gawasis {
        id: 429,
        type: 3,
        size [40, 30]
        title {
            text: "Mersa Gawasis",

        }
        subtitle {
            text: "Nad brzegiem Morza Czerwonego",

        }
        content {
            text: "@PO królu dwóch krain! Teraz kiedy zjednoczyłeś Egipt musimy rozwinąć stosunki handlowe z miastami na całym świecie aby zwiększyć bogactwo Egiptu. @PPonieważ twoim ludziom lepiej się wiedzie, domagają się bardziej egzotycznych towarów. Znudziła im się już biżuteria i powszechnie-dostępne artykuły. Teraz domagają się rarytasów takich jak np. kadzidło. Dwór i ja, twój zaufany minister radzimy założyć port na morzu Czerwonym w Mersie. Z Mersy szlak handlowy prowadzi do Puent skąd można importować najlepsze kadzidło na świecie, ale po wysokiej cenie. @POprócz tego że w Mersie znajdują się umiarkowane ilości złota i rudy miedzi, miasto utrzymuje się z produkcji różnych artykułów. Spore zyski czerpie z importu surowców naturalnych i eksportu wyprodukowanych towarów.  @PPodczas gdy Ty zajmujesz się Mersą, jeden z Twoich nomarchów zakłada nowe centrum handlowe w Nubii. Jego miasto Mirgissa może być zaatakowane, dlatego przygotuj się mój Faraonie na wysłanie mu pomocy. @PRządzona przez Ciebie Mersa stanie się jednym z najpiękniejszych miast w Królestwie, dobrym na miejsce spoczynku dla ciebie i twojej rodziny. Kiedy już wybudujesz port nie zapomnij przygotować sobie miejsca na życie pośmiertne. Mauzoleum i piramida będą wspaniałą kwaterą dla Ciebie i twojej rodziny kiedy wejdziesz na Pole Trzcin."
        }
    }
    message_mission_semna {
        id: 430,
        type: 3,
        size [40, 30]
        title {
            text: "Semna",

        }
        subtitle {
            text: "Zagrożenie",

        }
        content {
            text: "@PNajjaśniejszy faraonie wszystko o co twoja rodzina walczyła tak zaciekle jest w niebezpieczeństwie. Nubijska flota patroluje Nil uderzając w samo serce państwa egipskiego, plądrując zarówno miasta jak i wsie. Nubijczycy atakują też statki handlowe, z których kradną towary. Aby pomóc północnym miastom odeprzeć nieprzyjaciela wyślij wojsko i okręty tam gdzie jest to konieczne. @PBy uniemożliwić Nubijczykom ponowny najazd na nasze wody, twoi doradcy wojskowi radzą abyś wybudował kompleks fortów między drugą, a trzecią kataraktą Nilu. Forty stanowić będą zaporę odpychającą Nubijczyków na południe.    @PSukces w konflikcie z Nubijczykami zależy od zdobycia miasta Kuban, które jest miastem bogatym, a opanowanie go sparaliżuje nubijską gospodarkę. Kiedy je zdobędziesz, możesz rozpocząć import piaskowca na swoje mauzoleum w Semnie, które będzie przypominać o twojej dominacji nad niepokornym Nubijczykami.     @PPrzed tobą jeszcze wiele wyzwań. Uważaj na burzę rodzącą się na południu. Tętent kopyt słychać w całym Kaanie, a szybkie jak błyskawica rydwany niszczą wszystko co spotkają na drodze. Te rydwany jakich nie widział jeszcze nikt to Hyksosi. Zauważono już chmury na egipskim horyzoncie. Powinieneś przygotować się na nadchodzące niebezpieczeństwo."
        }
    }
    message_mission_bubastis {
        id: 431,
        type: 3,
        size [40, 30]
        title {
            text: "Bubastis",

        }
        subtitle {
            text: "Bast",

        }
        content {
            text: "@PNajjaśniejszy Faraonie, przy pomocy pewnych szlaków handlowych powinniśmy pokazać Egiptowi co płynie z bogactwa i sukcesu. Bubastis jest idealnym miejscem na miasto, z którego możemy bronić nasze cenne szlaki handlowe na wschód, a jednocześnie złożyć hołd bogini Bastet, która opiekuje się Egiptem. @PMiasto Bastet musi być wyjątkowe. Musi być piękne jak kwiat lotosu pokryty rozrywkami, szkołami, bibliotekami i świątyniami. Jego mieszkańcy powinni być zaopatrzeni w towary luksusowe łącznie z importowanymi kadzidłami. Po zakończeniu budowy Bubastis będzie skarbem w koronie. @PW czasie budowy zwróć uwagę na burzę rodząca się na wschodzie. Tętent kopyt słychać w całej Kaanie, a szybkie jak błyskawica rydwany niszczą wszystko co spotkają na drodze. Te rydwany jakich nie widział jeszcze nikt to Hyksosi. Chmury zauważono już na egipskim horyzoncie. Powinieneś przygotować się na nadchodzące niebezpieczeństwo."
        }
    }
    message_mission_hermopolis {
        id: 432,
        type: 3,
        size [40, 30]
        title {
            text: "Hermopolis",

        }
        subtitle {
            text: "Egipt odzyskany",

        }
        content {
            text: "@Po Królu dwóch krain, Egipt błaga o Twoją pomoc. Wrodzy Hyksosowie najechali nasz kraj i założyli swoją stolicę w Avaris. Z Avaris sparaliżowali wiele naszych dróg handlowych. Musimy powstrzymać ich atak zanim będzie za późno. @PJeśli jest to możliwe, wielki Faraonie, powinniśmy odzyskać Hermopolis, które zaatakowali ci podli najeźdźcy. Powinniśmy także zbudować silną armię i flotę, gdyż być może będziemy musieli wspomóc naszych rodaków z południa w odparciu najazdu. Zwrócą się oni do Ciebie, synu Ra, o pomoc. Ale teraz my też mamy nową broń! Nasi mądrzy dowódcy wojskowi stali się biegli w używaniu straszliwego rydwanu, który skierujemy przeciwko naszym wrogom i odepchniemy od nas. Kiedy tego dokonamy, powinniśmy zbudować fort w Synaju w Sharuhen, aby zabezpieczyć się przed inwazją od wschodu. @PGdybyśmy mieli kłopoty tylko na północy! Z naszej południowej granicy donoszą że Nubijczycy po raz kolejny korzystają na chaosie w Egipcie i że zajęli ponownie południowe miasta Mirgissa i Semna. Pamiętając o tej stracie musimy jednak najpierw wyprzeć Hyksosów z ich pozycji abyśmy mogli zając się południem.  @PHyksosowie to najbardziej pogańscy najeźdźcy. Właśnie dowiedzieliśmy się, że zbezcześcili piramidę w Hermopolis. Ukradli wszystkie środki jakie pochowany Faraon potrzebuje na Polu Trzcin. Musimy dostarczyć więc nowych dóbr, aby pochowany tu Faraon mógł się cieszyć życiem wiecznym."
        }
    }
    message_mission_lykopolis {
        id: 433,
        type: 3,
        size [40, 30]
        title {
            text: "Lykopolis",

        }
        subtitle {
            text: "Egipt odzyskany",

        }
        content {
            text: "@PO Królu dwóch krain, Egipt błaga o Twoją pomoc. Wrodzy Hyksosowie najechali nasz kraj i założyli swoją stolicę w Avaris. Z Avaris sparaliżowali wiele naszych dróg handlowych. Musimy powstrzymać ich atak zanim będzie za późno.  @PTutaj w Lykopolis jesteśmy bezpieczni w razie nagłego ataku, mimo tego że Hyksosowie żądają haraczu. Być może będziemy musieli dostarczyć naszym sojusznikom na północy wojsko i broń aby pomóc odeprzeć inwazję Hyksosów. Oni zwrócą się do Ciebie o pomoc, Wielki Faraonie. Ale teraz my też mamy nową broń! Nasi mądrzy dowódcy wojskowi stali się biegli w używaniu straszliwego rydwanu, który skierujemy przeciwko naszym wrogom i odepchniemy od nas.  @PGdybyśmy mieli kłopoty tylko na północy! Z naszej południowej granicy donoszą, że Nubijczycy po raz kolejny korzystają z chaosu w Egipcie i że zajęli południowe miasta: Mirgissa i Semna. @PJeżeli Egipt ma przetrwać te burzliwe chwile, wiele będą musieli włożyć w to wysiłku generałowie na lądzie i na rzece. Aby zdopingować Twoich dwóch najlepszych dowódców, przyrzekliście wybudować każdemu z nich własną piramidę, równie efektowną jak Twoja. Traktując obietnice poważnie, dzielnie walczą oni używając całej swej mocy.  @PJeżeli jest to możliwe wybuduj w Lykopolis trzy wspaniałe piramidy, jedną dla siebie i po jednej dla każdego z generałów. Te trzy piramidy zajmą dużo miejsca, więc będziesz musiał poświęcić drogocenne surowce żeby je wznieść. Być może będziesz musiał rozszerzyć swoje miasto na drugi brzeg Nilu aby uzyskać surowce potrzebne do dalszego rozwoju miasta."
        }
    }
    message_mission_byblos {
        id: 434,
        type: 3,
        size [40, 30]
        title {
            text: "Byblos",

        }
        subtitle {
            text: "Ekspansja i podboje",

        }
        content {
            text: "@PEgipt wybrnął z niedawnych kłopotów na nowo wzmocniony. Byblos ze swoimi bujnymi lasami i bogatymi złożami miedzi, jest nasz. Z Twoją obecnością, miasto z pewnością będzie się wspaniale rozwijać, dzięki czemu powstanie Nowe Królestwo.  @PAh, jakiego niepokojącego odkrycia dokonaliśmy po podboju Byblos! Hetyci, nowi, groźni ludzie rozprzestrzenili się na większości terytorium Azji i niektórzy twierdzą że ich imperium może rywalizować pod względem wielkości z naszym. Teraz skierowali swoje pożądliwe oczy na bogactwa Byblos. Jeżeli nie jesteśmy dobrze przygotowani na ich atak to możemy łatwo utracić Byblos. @PPrzygotowując się do spotkania z Hetytami musimy na wieczność utrzymać Byblos pod panowaniem Egiptu. Z Twoim błogosławieństwem, o Faraonie, wzniesiemy serię trzech obelisków, dwa małe i jeden duży, głoszących Twoją władzę i potęgę w najdalszych zakątkach Twojego Imperium. Te potężne pomniki będą przypominać mieszkańcom Byblos komu mają być lojalni.  @PPodczas gdy zajmujemy się sprawami Byblos, inne regiony są wciąż narażone na atak. Nubijczycy przesunęli się na północ aż do pierwszej katarakty, więc musimy pomóc naszym sojusznikom w ich odparciu. Z Rowarty donoszą o nowym, tajemniczym wrogu, Ludziach Morza. Trzeba zniszczyć obydwu wrogów jeśli Egipt ma zdobyć chwałę. Żeby pokazać swoją moc, wyślij wojsko i okręty na nasze wezwanie."
        }
    }
    message_mission_kuban {
        id: 435,
        type: 3,
        size [40, 30]
        title {
            text: "Kuban",

        }
        subtitle {
            text: "Chwała Egiptu",

        }
        content {
            text: "@PPo tym jak szczęśliwie wypędziliśmy Hyksosów z naszego kraju, nasza ziemia jest gotowa na odrodzenie. Nowe Królestwo będzie jeszcze potężniejsze niż dotychczas. O najbardziej nobliwy z Faraonów, Kuban jest idealnym miejscem do rozpoczęcia budowy tego Królestwa. Złoto, które się tam znajduje pozwoli nam stworzyć nowy wizerunek Egiptu. @PMimo tego, że Egipt stoi u progu wielkości, kilka drażliwych problemów wciąż pozostaje nierozwiązanych. Wiele miast nadal odbudowuje się ze zniszczeń spowodowanych przez Hyksos i może potrzebować pomocy Faraona. W innych regionach, starzy wrogowie Egiptu nadal atakują, a nowi wrogowie, tacy jak Ludzie Morza najeżdżają nasze północne wybrzeże. Musisz być przygotowany do obrony pozostałych miast Egipskich przed naszymi wrogami, zarówno starymi jak i nowymi.  @PPotęga Egiptu umacnia się i wiele miast jest gotowych na rozwój handlu. Niektóre z tych miast znają nasze obyczaje i zauroczone Twoją siłą uważają się za Egipskie. Inne zaś są obce dla nas i handlują z nami po raz pierwszy. Dla chwały Egiptu wykorzystaj te układy aby dostarczyć Twoim ludziom wszystko czego zapragną.  @PAby wprowadzić kraj w nową erę, Twoi królewscy architekci pragną zbudować dwie piramidy i wspaniałe mauzoleum dla Ciebie. Będą one symbolizować bogactwo i potęgę którą przyniosłeś do Egiptu."
        }
    }
    message_mission_avarist {
        id: 436,
        type: 3,
        size [40, 30]
        title {
            text: "Rowarty",

        }
        subtitle {
            text: "Ludzie Morza",

        }
        content {
            text: "O Najjaśniejszy Panie, nasza pozycja w Azji jest silna i nie zagrożona, a granice znowu sięgają aż po Nubię. Niestety kłopoty na północnym wybrzeżu narastają. Ludzie Morza stają się coraz bardziej agresywni, bezkarnie napadają na nasze miasta. Tylko Twoja obecność zapewni pobicie tego groźnego i sprytnego wroga. Jeżeli zaangażujesz flotę wspartą przez silną armię, z pewnością pokonamy Ludzi Morza. @PPodczas gdy walczysz z Ludźmi Morza, Twoi odważni nomarchowie podbijają świat. Jeżeli odniosą sukcesy, Egipt będzie rządził terenem od okolic wielkiej rzeki Eufrat w Azji, aż po rozległe Kuszyckie miasto Kerma na południu. Jeśli Twoi nomarchowie zwyciężą, Twoja Dynastia zapisze się w historii jako najpotężniejsza dynastia która rządziła Egiptem.  @PTwoje rozległe wpływy zaobserwował Mykeny, nowy partner handlowy z dalekich stron. Król Myken dowiedział się o świetności i bogactwie Egiptu i życzy sobie handlować z nami. O Faraonie, jeżeli się zgodzisz otworzyć Tę drogę handlową, Twoi poddani będą mieli zapewnione takie egzotyczne towary jakich jeszcze nie widzieli.  @PŻeby urządzić Twojej rodzinie życie pośmiertne, musisz wybudować dwa imponujące mauzolea i wspaniałą ceglaną piramidę. Te budowle będą wszystkim przypominać o Twoich czynach zarówno na polu bitwy jak i poza nim."
        }
    }
    message_mission_kahun {
        id: 437,
        type: 3,
        size [40, 30]
        title {
            text: "Kahun",

        }
        subtitle {
            text: "Chwała Faraona",

        }
        content {
            text: "Łaskawy Faraonie, Ty przywróciłeś pokój i rozkwit naszemu narodowi. Pod Twoimi mądrymi rządami Egipt stał się ponownie silnym i wspaniałym krajem.  Wszyscy nomarchowie są Ci lojalni i nic nam nie grozi.   @PPo wykonaniu wszystkich celów Twojej rodziny, nadszedł czas żeby utrwalić zdobycze Twojej wielkiej Dynastii. Aby tego dokonać konieczne jest wybudowanie najwspanialszej piramidy jaką Egipt kiedykolwiek widział, piramidy nawet większej od Khufu w Rostja. Członkowie Twojej szacownej rodziny poświęcili wiele na długiej drodze do Twojej potęgi w Egipcie. Za bohaterstwo oni także muszą być uhonorowani mauzoleum z piaskowca. Idealnym miejscem dla tych pomników jest Kahun w bogatym regionie Fayuum. Stamtąd w trakcie budowy Twojej wielkiej piramidy będziesz mógł uczestniczyć we wszystkich pracach rządu i reagować na prośby o towary, których twoje miasta mogą potrzebować."
        }
    }
    message_mission_buto {
        id: 438,
        type: 3,
        size [40, 30]
        title {
            text: "Buto",

        }
        content {
            text: "@PZ pomocą Twojej rodziny, udało się królowi Thinitów - Hor-Aha zjednoczyć królestwa Górnego i Dolnego Egiptu, ogłosić się faraonem całego Egiptu i założyć imponującą stolicę w Memfis. @PTwój Klan przeprowadził się po raz kolejny, do mokrego regionu Delty w dolnym Egipcie - Buto. Okręty Kanaenejczyków ciągle zagrażają temu regionowi i być może będziesz musiał wysłać tam kilka swoich okrętów.  @PTwoja rodzina uzyskała imponujący status.  W związku z tym oczekuje się, że zanim opuścisz ten świat podejmiesz się wybudowania cudownego grobowca - mastaby - w którym umieści się Twoje ciało w drodze do życia pośmiertnego. @PJednak najpierw musisz wybudować farmy na brzegach Nilu, aby wykorzystać bogatą ziemię powstałą wskutek corocznego wylewu. To umożliwi Twojemu ludowi rozwijać się i wzbogacać, aby wybudować twój grobowiec. Ale uważaj, bo wiele niebezpieczeństw kryje się w tych życiodajnych wodach, np. zabójcze krokodyle i hipopotamy oraz moskity roznoszące malarię.  @L@L Uprawianie równin zalewowych @PMusisz budować farmy dokładnie na mule powodziowym, żeby wykorzystać jego zwiększoną urodzajność. W przeciwieństwie do większości farm, te na mule nie wymagają ciągłej obecności pracowników, ale potrzebują stałej pracy chłopów z obozów pracy, którzy będą uprawiać pola. Zbuduj obozy pracy w pobliżu farm, aby chłopi nie musieli chodzić za daleko aby się do nich dostać. @G56 @L@PCo roku Nil wylewa z brzegów i wzbogaca glebę bogatym, żyznym mułem. Chłopi zbierają doroczne plony zaraz przed wylewem i składają je w Twoich spichlerzach. Ponieważ jest tylko jeden zbiór w roku, musisz zapewnić odpowiednią ilość spichlerzy aby magazynować taką ilość żywności, która wystarczy dla całej, powiększającej się populacji."
        }
    }
    message_mission_pi_yer {
        id: 439,
        type: 3,
        size [40, 30]
        title {
            text: "Pi-Yer",

        }
        subtitle {
            text: "Najazd Ludów Morza",

        }
        content {
            text: "@PSytuacja na zachodzie jest ostatnio coraz bardziej napięta.  Zwiadowcy donoszą, że na wybrzeżu Cyrenajki pojawiło się kilka plemion barbarzyńców mówiących obcymi językami.  Co gorsza, sprzymierzyli się oni z Marajem, synem Dida, króla Libii i wroga Egiptu.   @PFaraona Meneptaha doszły słuchy, że ci źli ludzie, wraz ze swymi kobietami, dziećmi i całym dobytkiem wkrótce w poszukiwaniu ziemi do zamieszkania ruszą na wschód, ku żyznej delcie Nilu - naszej ojczyźnie!  W oazach Siwi i Farafra na północy już miało miejsce kilka drobnych potyczek.  Na drodze tej wolno poruszającej się bandy dzikusów leży teraz Twoje miasto Pi-yer, u którego bram mogą się pojawić lada moment.  Faraon nakazał, byś - jeśli tak się stanie - za wszelką cenę powstrzymał ich marsz! @PBędziesz musiał sprowadzić drewno, by zbudować z niego solidne okręty, oraz miedź do wyrobu broni.  Na szczęście dzięki wielkiemu zwycięstwu pod Kadesz Ramzesa II, ojca naszego ukochanego Meneptaha, groźni niegdyś Hetyci nie sprawiają już dziś kłopotów. Umocnij miasto i przygotuj swe lojalne oddziały na śmiertelny bój."
        }
    }
    message_mission_migdol {
        id: 440,
        type: 3,
        size [40, 30]
        title {
            text: "Migdol",

        }
        subtitle {
            text: "Przepędź Asyryjczyków",

        }
        content {
            text: "@POd czasów ojca faraona Taharki, wielkiego Szabaki, który zjednoczył Górny i Dolny Egipt i pomógł w Palestynie naszym braciom uciskanym przez Asyrię, konflikt z okrutnymi  Asyryjczykami przybrał na sile.  Strzeż się!  Pachołkowie pogańskiego króla Asarhaddona znowu ruszyli na wyprawę wojenną i jak zwykle zwrócili swe oczy ku żyznym ziemiom Egiptu.  Nadeszła pora, byś rozsławił swe imię!  Twoim zadaniem jako namiestnika faraona w pogranicznym Migdol na skraju delty Nilu będzie odpieranie kolejnych ataków najeźdźców ze wschodu.   @PMusisz należycie wyszkolić swych żołnierzy i podjąć działalność handlową, by zapewnić im broń lub surowce do jej produkcji. @PDziałaj zdecydowanie!  Tylko taka potężna forteca może zagwarantować bezpieczeństwo Egiptowi.  Jeśli zdołasz się w niej utrzymać przez siedem lat, pokonamy Asyryjczyków.  Miłościwie panujący nam faraon Taharka, drugi syn Szabaki, będzie Cię obserwował!"
        }
    }
    message_mission_tanis {
        id: 441,
        type: 3,
        size [40, 30]
        title {
            text: "Tanis",

        }
        subtitle {
            text: "Odrodzenie floty",

        }
        content {
            text: "@POd wielu pokoleń święte ziemie Egiptu cierpią pod okrutnymi rządami Persji. Potęga przeklętych Babilończyków nie jest już jednak tak wielka jak kiedyś.  Pochłonięci intrygami politycznymi w Grecji, nie zdołali zapobiec kilku powstaniom Egipcjan, którzy w końcu zaczęli zrzucać znienawidzone perskie jarzmo.  Tymczasem faraon Achorys dowiedział się, że Artakserkses II wysłał ku naszym brzegom flotę dowodzoną przez admirała Konona (greckiego lokaja na perskim żołdzie).  Mądry faraon uznał, że do powstrzymania tej inwazji niezbędne będzie stworzenie silnej egipskiej floty na Nilu.  Jako gubernator Tanisu przez następne dziesięć lat musisz zbudować solidne okręty i wyszkolić mężnych żołnierzy, którzy będą strzegli Egiptu na ziemi i wodzie. @PBędziesz musiał nawiązać kontakty handlowe z Enkomi na Cyprze, by sprowadzać stamtąd najwyższej jakości drewno dla stoczni.  Z tego samego źródła możesz też uzyskać miedź. Szlak wiodący ku wyspie jest bardzo niebezpieczny, gdyż biegnie w pobliżu wybrzeży Lewantu, kontrolowanych przez naszych wrogów.  Aby uzupełnić swe dochody, możesz zaopatrywać faraona w towary potrzebne na jego dworze. @PPamiętaj, że w tych ciężkich czasach o fundusze jest bardzo trudno.  Żeby wygrać, musisz umiejętnie handlować, jak i dowodzić żołnierzami."
        }
    }
    message_mission_alexandria_2 {
        id: 442,
        type: 3,
        size [40, 30]
        title {
            text: "Aleksandria",

        }
        subtitle {
            text: "Aleksander Wielki",

        }
        content {
            text: "@PWielki Aleksander, syn Filipa II Macedońskiego i pogromca Babilończyków, zaszczycił swą obecnością egipską ziemię.  Wraz z jego nadejściem uciekł w pośpiechu ostatni skorumpowany perski satrapa.  Złożywszy w Memfis ofiarę świętemu bykowi Apisowi, Aleksander został uznany za faraona.  To dzień radości dla wszystkich Egipcjan!  Przed wyruszeniem w drogę do wyroczni Ammona w oazie Siwi nasz przywódca postanowił założyć nowe miasto, które pewnego dnia mogłoby stać się stolicą jego rozległego imperium.  W swej nieskończonej mądrości na pierwszego burmistrza przyszłej metropolii wybrał Ciebie! @PWielki Aleksander chojnie przydzielił Ci środki na rozpoczęcie prac budowlanych i polecił usługi świetnego greckiego architekta Dinokratesa.  Kiedy powróci za dwanaście lat, spodziewa się zobaczyć kwitnące miasto - potęgę handlową, kulturalną i wojskową.  @PNasz przywódca znalazł nawet czas, by osobiście wytyczyć przebieg dwóch głównych arterii w swym mieście.  Ulica Baldachimowa będzie prowadzić dokładnie ze wschodu na zachód; druga, prostopadła do niej, połączy przylądek Lochias z jeziorem Mariut na południu. @PJako zaufany wykonawca projektu Aleksandra powinieneś jak najszybciej wybudować port i rozpocząć dochodowy handel.  Kupców na nasze towary nie powinno brakować, zwłaszcza na pszenicę, jęczmień, papirus i płótno.  Nie zapominaj jednak również o rozwijaniu kultury w mieście, a także zapewnieniu mu obrony przed wszelkiej maści złoczyńcami, którzy marzą o złupieniu Egiptu."
        }
    }
    message_mission_ptolemy_alexandria {
        id: 443,
        type: 3,
        size [40, 30]
        title {
            text: "Aleksandria Ptolemeuszów",

        }
        subtitle {
            text: "Światło we mgle",

        }
        content {
            text: "@PDzieło Aleksandra Wielkiego nie zginęło. Choć jego doczesne szczątki spoczęły w aleksandryjskim mauzoleum, sama Aleksandria kwitnie.  Teraz Ty, Ptolemeusz I Soter, musisz kontynuować to, co rozpoczął szlachetny Aleksander.  W ciągu ledwo 30 lat od założenia nasze miasto wyrosło na prężny ośrodek handlowy, zaopatrujący okolicznych mieszkańców w potrzebną im żywność i luksusowe towary.  Aby zapewnić Aleksandrii dalszy rozwój gospodarczy, a zawijającym tu statkom bezpieczeństwo, zbuduj wielką latarnię na wyspie Faros, nieopodal wejścia do portu.  Jej światło będzie wskazywać drogę żeglarzom, by nie zbłądzili na pobliskie mielizny. @PNie mniej ważny od handlu jest też rozwój kulturalny i umysłowy aleksandryjczyków.  Pod Twoim przywództwem miasto może teraz stać się również intelektualną stolicą znanego świata.  Zbuduj wielką Bibliotekę i gromadź w niej dzieła sławnych myślicieli z bliska i daleka.  Do takiego wspaniałego ośrodka wiedzy i nauki uczeni będą ściągać zewsząd jak mrówki do miodu.   @PDo wzniesienia tych budowli trzeba będzie sprowadzić odpowiedni budulec, taki jak biały marmur.  Jego doskonałym źródłem jest Enkomi na Cyprze.   @PNie zapomnij też o rozbudowie armii.  Czasy są niespokojne i raz po raz wybuchają jakieś konflikty. Być może będzie trzeba wysłać żołnierzy na odległe rubieże, by strzegli interesów Egiptu i bronili jego honoru."
        }
    }
    message_mission_maritis {
        id: 444,
        type: 3,
        size [40, 30]
        title {
            text: "Maritis",

        }
        subtitle {
            text: "Cezar i Kleopatra",

        }
        content {
            text: "@PZ każdym dniem rośnie potęga cesarstwa rzymskiego i poszerzają się jego granice.  Echa walki o władzę w Rzymie dotarły i do naszego odległego kraju.  Po niedawnym zabójstwie Pompejusza na egipskiej ziemi Juliusz Cezar przejął niepodzielnie kontrolę nad potężnymi rzymskimi legionami i skierował swój wzrok ku bogactwom Egiptu. Jego uwagę zwróciła też nasza mądra i piękna królowa Kleopatra VII, córka Ptolemeusza XII. Cezar chce przy jej pomocy jeszcze bardziej umocnić wpływy Rzymu w Egipcie, ale i sprytna Kleopatra planuje wykorzystać Cezara dla wzmocnienia swej dynastii. @PPrzybycie Cezara i jego niepopularnych Rzymian doprowadziło do buntu mieszkańców Aleksandrii.  Tłum, podburzony przez młodszego brata Kleopatry, Ptolemeusza XIII, otoczył Cezara i jego ludzi w królewskiej dzielnicy miasta.  Na ulicach wybuchły zacięte walki, które pochłonęły wiele ofiar. Aby zapewnić sobie drogę ucieczki przez morze, Cezar nakazał spalić egipską flotę stojącą na kotwicy w aleksandryjskim porcie.  Niestety, od ognia zajęła się także część magazynów na brzegu, w wyniku czego spłonęły ogromne ilości papirusowych zwojów należących do Biblioteki.   @PNa odsiecz Cezar wezwał też z Syrii wiernego Mitradatesa i jego wojska. Ten, zdobywszy pograniczną twierdzę Peluzjum, pospieszył w stronę Aleksandrii, obchodząc łukiem deltę Nilu, by podejść do miasta od południowego wschodu. Jego przednie oddziały obozują już nieopodal wioski Maritis na wschodnim brzegu jeziora Mariut, przygotowując się do pokonania ostatniego etapu podróży.  @PNieszczęsny Ptolemeusz XIII dowiedział się, że nadciąga pomoc dla Cezara i na czele swej znacznie liczniejszej armii wyruszył z Aleksandrii na południowy wschód.  Zapowiada się rozstrzygająca bitwa nad jeziorem Mariut.  Czy jako dowodzący rzymskimi legionami Mitradates potrafisz pokonać buntowników Ptolemeusza i przedrzeć się do uwięzionych w mieście Cezara i Kleopatry?  Ich los spoczywa w Twoich rękach."
        }
    }
    message_mission_cleopatra_alexandria {
        id: 445,
        type: 3,
        size [40, 30]
        title {
            text: "Aleksandria Kleopatry",

        }
        subtitle {
            text: "Dziedzictwo królowej",

        }
        content {
            text: "@PŚmierć Cezara, zasztyletowanego przez nikczemnych spiskowców, pogrążyła rzymskie imperium w chaosie, a Ciebie, Kleopatro, w wielkiej żałobie.  Odszedł Twój ukochany, nauczyciel, powiernik i potężny sojusznik.  Na swego następcę wyznaczył Oktawiana, adoptowanego nastoletniego wnuka swej siostry, ale nominalnie głową państwa został bardziej doświadczony Marek Antoniusz, pełniący dotąd funkcje konsula.  W testamencie Cezar nie wspomniał ani słowem o synu, jakiego mu urodziłaś, Ptolemeuszu Cezarze, zwanym Cezarionem. Pragnąc zapewnić bezpieczeństwo sobie i dziecku oraz, rzecz jasna, zachować władzę w Egipcie, wyruszyłaś z Rzymu do Aleksandrii.  @PMimo tylu mil dzielących Cię od Rzymu nie możesz uciec od tamtejszych krwawych intryg.  Potężni politycy wciąż walczą o władzę. Twoje poparcie i dostęp do bogactw Egiptu byłyby wielkim atutem dla każdej ze stron konfliktu.  Sojusz ze zwycięską frakcją będzie miał kluczowe znaczenie: jeśli postawisz na tych, którzy przegrają, Egipt może upaść.  Niedawno miała miejsce dramatyczna bitwa pod Filippi, gdzie Marek Antoniusz rozgromił siły Brutusa i Kasjusza. Wraz z Oktawianem i Lepidusem zawarł triumwirat, który wspólnie rządzi imperium, przy czym Antoniuszowi przypadła jego wschodnia część z Egiptem. @PWkrótce po bitwie Marek Antoniusz wezwał Cię do Tarsu w Azji Mniejszej, byś mu wyjaśniła, dlaczego zwlekasz z udzieleniem mu poparcia.  Zignorowałaś to wezwanie, bo nie jesteś niczyim pieskiem przybiegającym na każde zawołanie. Lepiej niż ktokolwiek inny wiesz również, że z Rzymianiami bezpieczniej spotykać się na własnym terenie i na własnych warunkach. @PTak więc, Kleopatro, powróciłaś do Aleksandrii i do Egiptu.  Czas zająć się rozbudową tego wspaniałego miasta, założonego przez Aleksandra Wielkiego, którego grobowiec wciąż odwiedzają tłumy pielgrzymów.  Tutejsza Biblioteka nadal ściąga uczonych z całego świata, a cudowna latarnia morska na wyspie Faros rozświetla drogę żeglarzom płynącym przez zdradzieckie wody ku aleksandryjskiemu portowi.  Możesz teraz uczynić miasto jeszcze piękniejszym, budując w nim na cześć swego dawnego ukochanego i syna, którego mu urodziłaś, olbrzymie Cezareum. Zadbaj też o własną przyszłość, wznosząc drugie mauzoleum dla samej siebie, w którym potomni będą Cię czcić, gdy odejdziesz w zaświaty.   @PKiedy Marek Antoniusz wyśle do Ciebie następne zaproszenie, może uczyni to nieco bardziej taktownie?"
        }
    }
    message_mission_actium {
        id: 446,
        type: 3,
        size [40, 30]
        title {
            text: "Akcjum",

        }
        subtitle {
            text: "Antoniusz i Kleopatra",

        }
        content {
            text: "@PSzlachetna królowo Kleopatro VII, żono Cezara, a teraz Marka Antoniusza, przyszłość Egiptu spoczywa w Twoich rękach, te zaś w rękach Rzymianina, który pragnie zdobyć władzę w rzymskim imperium.   @PPotrzebując nieprzebranych bogactw Egiptu, ale także Twej miłości i oddania, Antoniusz zgodził się na ślub. Niestety, wieści o tym związku wywołały skandal w Rzymie!  Jak dobrze wiedziałaś, Antoniusz był wciąż mężem Oktawii, siostry Oktawiana, prawowitego następcy Cezara i współwładcy rzymskiego imperium. Ta poligamia wzburzyła dotychczasowego sojusznika. Zdaniem Oktawiana Antoniusz nie tylko splamił honor jego siostry i rodu Cezara, ale także całego Rzymu.  Chcąc zmyć hańbę i ostatecznie rozstrzygnąć walkę o władzę w Rzymie, Oktawian wyzwał Twego kochanka Antoniusza, by stanął do walki.  Wspierany przez Ciebie i egipską flotę,  Antoniusz rozbił obóz niedaleko greckiego Akcjum.  W miejscu tym znajduje się świetny port, mogący dać schronienie wielu Twoim okrętom.   @PMusisz szybko rozbudować swe wojska, a zwłaszcza flotę. Oktawian przysiągł powrócić we wrześniu 31 roku. @PLos Twój i Marka Antoniusza, a także Egiptu i Rzymu, znowu zależy od sprawności i męstwa żołnierzy."
        }
    }
    message_mission_thutmose_valley {
        id: 447,
        type: 3,
        size [40, 30]
        title {
            text: "Totmes w Dolinie",

        }
        subtitle {
            text: "Pierwszy grobowiec",

        }
        content {
            text: "@PPo wielu wspaniałych zwycięstwach na odległych polach bitewnych w obronie Egiptu i jego ludu faraon Totmes uznał, że nadeszła już pora, by zacząć przygotowania do podróży w zaświaty.  W tym celu polecił Ci jak najszybsze przystąpienie do budowy grobowca.  Załóż na zachodnim brzegu Nilu wieś, w której będą mogli zamieszkać robotnicy.  W skałach na zachód od wsi wybierz odpowiednie miejsce pod grobowiec.  Do wykuwania komór będziesz potrzebował wykwalifikowanych kamieniarzy, a do wykonywania ozdób i malowideł utalentowanych artystów.   @PRobotnikom pracującym pod ziemią będzie potrzebne światło, dlatego musisz także zbudować warsztat produkujący dla nich lampy, który trzeba będzie zaopatrywać w gliniane naczynia i olej.  Nie zapomnij też o uprawach henny niezbędnej malarzom do uzyskania pięknych kolorów."
        }
    }
    message_mission_tutankhamun_valley {
        id: 448,
        type: 3,
        size [40, 30]
        title {
            text: "Tutenchamon w Dolinie",

        }
        subtitle {
            text: "Śmierć Tutenchamona",

        }
        content {
            text: "@PNaszego ukochanego młodego faraona Tutenchamona dotknęło straszliwe nieszczęście!  Okrutny los przerwał jego tak świetnie się zapowiadające panowanie.  Z powodu tej nieoczekiwanej, przedwczesnej śmierci musisz dopilnować, by robotnicy w Deir el-Medina dołożyli wszelkich starań przy budowie kolejnej  królewskiej komnaty wiecznego spoczynku.  Grobowiec musi zostać zaopatrzony we wszystko, co będzie potrzebne Tutenchamonowi podczas podróży w zaświaty i gotów na przyjęcie jego szczątków w ciągu kilku bardzo krótkich lat.  Szybkość ma tu podstawowe znaczenie!"
        }
    }
    message_mission_seti_valley {
        id: 449,
        type: 3,
        size [40, 30]
        title {
            text: "Seti w Dolinie",

        }
        subtitle {
            text: "Grobowiec dla faraona",

        }
        content {
            text: "@PNasz najpotężniejszy faraon Seti, syn Ramzesa I, ogłosił, że pragnie już teraz rozpocząć przygotowania do swej podróży w zaświaty.  W tym celu rozpoczniesz budowę jego grobowca w Dolinie Królów.  Niech Twoi robotnicy nie szczędzą wysiłków.  Zadbaj o to, by po zakończeniu budowy nic przez długie lata nie było w stanie rywalizować z grobowcem pod względem kunsztu wykonania. @PPodczas prac budowlanych musisz też podjąć odpowiednie działania przeciwko świętokradcom!  Ostatnio pojawiły się doniesienia o bandach chciwych rabusiów, którzy okradając grobowce zakłócają spokój zmarłych faraonów.  Biada Ci, jeśli pozwolisz, by ktokolwiek sprofanował w ten sposób ktoryś z grobowców w Dolinie Królów."
        }
    }
    message_mission_sumur {
        id: 450,
        type: 3,
        size [40, 30]
        title {
            text: "Sumur",

        }
        subtitle {
            text: "Ziemie Lewantu",

        }
        content {
            text: "@PChwała królewskiemu gubernatorowi, regentowi Lewantu i lojalnemu poddanemu naszego faraona, syna boga Ra.  Jakież to szczęście, że żyjemy w czasach, kiedy władza Egiptu sięga od najdalszych rubieży Nubii po wybrzeża Lewantu.  Nieskończona jest mądrość naszego nowego faraona, najczcigodniejszego Ramzesa II. W swej bezgranicznej łaskawości powierzył Ci on we władanie tę piękną ziemię, będącą dziś częścią egipskiego imperium.  @PRegion ten, choć wciąż jeszcze niebezpieczny, ma wiele bogactw, które czekają na eksploatację.  Na zielonych pagórkach rosną wysokie lasy dające znakomite drewno, które doskonale nadaje się na rydwany i budulec.  Tu i ówdzie kryją się złoża miedzi, bardzo przydatne do wyrobu broni.  Drewno i miedź, tak rzadkie w naszej ojczyźnie, na pewno zostaną tam powitane z radością.  Musisz zatem założyć prężny port handlowy, przez który dobra te popłyną szerokim strumieniem. Faraon i egipski lud nie zapomną Ci tego.  @PAle uważaj!  Dopilnuj, by Twoi zaufani żołnierze byli wyposażeni w szybkie rydwany i dobrą broń, gdyż Hetyci, choć pokonani przez Setiego, ojca naszego faraona, są nadal groźni i mogą spróbować rzucić nam wyzwanie.  Silne oddziały wojska stacjonujące na tych nowych terenach mogą się okazać niezbędne do tłumienia powstań i na pewno przydadzą nam się w przyszłości. @PFaraon Ramzes II życzy też sobie, byś wzniósł tu obelisk na jego cześć, który by przypominał tutejszym mieszkańcom, komu mają teraz składać hołdy."
        }
    }
    message_mission_qadesh {
        id: 451,
        type: 3,
        size [40, 30]
        title {
            text: "Kadesz",

        }
        subtitle {
            text: "Bitwa pod Kadesz",

        }
        content {
            text: "@PKraj Amorytów, niedaleko wybrzeży Lewantu, drży przed potęgą Twoich legionów, błogosławiony faraonie.  Ziemie te słyną z rzadkich kamieni, ale i mieszkańcy są tu bardzo skorzy do buntów. Hetyci pod wodzą nikczemnego króla Muwatallisa raz jeszcze próbują odebrać nam tę krainę.  Pojmani szpiedzy twierdzą, że jego bandy są jeszcze daleko na na północy i nie stanowią zagrożenia.  Ale czy można w to wierzyć?  Rozważny wojownik nie odkłada w bitwie swej tarczy.   @PAby zadać kłam plotkom o rebelii, przybyłeś, nasz najłaskawszy faraonie, Ramzesie II, synu boga Ra, do warownego miasta Kadesz.  Na jego obrzeżach obozują już dwa z Twoich groźnych oddziałów rydwanów. To jeszcze nie wszystko.  Do dyspozycji masz też innych weteranów, a mianowicie doświadczonych żołnierzy, którzy niedawno walczyli pod Sumur.  Ale uważaj!  Sięgnij po te najwartościowsze oddziały dopiero wtedy, kiedy naprawdę zajdzie taka potrzeba. Rozważny wojownik zawsze bowiem trzyma w odwodzie zaufanych żołnierzy, na których może się oprzeć w razie ostateczności. @PPo rozbiciu tych żałosnych wrogów będziesz musiał ożywić kulejącą gospodarkę Kadeszu, by i ona przyczyniała się do rozwoju potęgi Egiptu.  Gromadź drogocenne kamienie i wynajmij najlepszych jubilerów, którzy będą produkować biżuterię dla lojalnych poddanych faraona. Popyt na luksusowe towary rzadkiej piękności na pewno będzie ogromny!"
        }
    }
    message_mission_abu_simbel {
        id: 452,
        type: 3,
        size [40, 30]
        title {
            text: "Abu Simbel",

        }
        subtitle {
            text: "Kolosy z Abu Simbel",

        }
        content {
            text: "@PCały kraj sławi naszego faraona, Ramzesa II.  Aby pamięć o jego panowaniu ngdy nie zaginęła, w Nubii ma powstać wielki pomnik i świątynia ku jego czci. Faraon osobiście wybrał najlepsze miejsce pod budowę. W Abu Simbel na zachodnim brzegu Nilu będziesz nadzorował robotników rzeźbiących w różowym piaskowcu cztery potężne posągi naszego władcy.  Powierzchnię pomnika, wykutego w litej skale, ozdobią przedstawienia bohaterskich czynów faraona podczas zwycięskiej bitwy pod Kadesz, które będą też przypominać Nubijczykom o potędze Egiptu. Choć bowiem w Nubii nie brak złóż złota i drogocennych kamieni, tamtejszy lud nie chce się pogodzić z egipskim panowaniem.  Dlatego musisz być zawsze gotów do obrony i wystawienia oddziałów na każde żądanie faraona. @PMożesz stąd wysyłać w inne rejony królestwa piaskowiec oraz inne cenne towary.  Trudno tu natomiast o drewno, potrzebne na budowę gigantycznych rusztowań wokół rzeźb, trzeba więc będzie nawiązać kontakty handlowe, by móc sprowadzać  ten materiał."
        }
    }
    message_mission_ramses_valley {
        id: 453,
        type: 3,
        size [40, 30]
        title {
            text: "Ramzes w Dolinie",

        }
        subtitle {
            text: "Niezrównany grobowiec",

        }
        content {
            text: "@PMinęło już wiele wspaniałych lat, od kiedy nasz faraon, najłaskawszy Ramzes II, oddziedziczył władzę w państwie po swym ojcu, Setim I.  Z błogosławieństwem Ra jego panowanie będzie jeszcze trwało długo.  Mimo to nadeszła już pora, by zacząć mu przygotowywać miejsce wiecznego spoczynku.  Nasz władca zażyczył sobie od architektów grobowca, który by przyćmił wszystkie dotąd zbudowane, nie wyłączając grobowca jego ojca.  Twoim zadaniem jest spełnić wolę faraona. @PUważaj jednak!  Część robotników i niewolników, tak tutaj, jak i w Dolnym Egipcie, burzy się przeciwko prawowitej władzy, dając posłuch pewnemu człowiekowi, który kiedyś wychował się na dworze naszego faraona. Buntownicy grożą, że zwrócą się do swego Boga i przy jego pomocy wymuszą na nas ustępstwa.  Kapłani rozważają, na ile poważne są owe groźby, ale oczekując na ich werdykt, rozsądniej będzie przygotować się na każdą ewentualność."
        }
    }
    message_mission_pi_yer_2 {
        id: 454,
        type: 3,
        size [40, 30]
        title {
            text: "Pi-Yer",

        }
        subtitle {
            text: "Najazd Ludów Morza",

        }
        content {
            text: "@PSytuacja na zachodzie jest ostatnio coraz bardziej napięta.  Zwiadowcy donoszą, że na wybrzeżu Cyrenajki pojawiło się kilka plemion barbarzyńców mówiących obcymi językami.  Co gorsza, sprzymierzyli się oni z Marajem, synem Dida, króla Libii i wroga Egiptu.   @PFaraona Meneptaha doszły słuchy, że ci źli ludzie, wraz ze swymi kobietami, dziećmi i całym dobytkiem wkrótce w poszukiwaniu ziemi do zamieszkania ruszą na wschód, ku żyznej delcie Nilu - naszej ojczyźnie!  W oazach Siwi i Farafra na północy już miało miejsce kilka drobnych potyczek.  Na drodze tej wolno poruszającej się bandy dzikusów leży teraz Twoje miasto Pi-yer, u którego bram mogą się pojawić lada moment.  Faraon nakazał, byś - jeśli tak się stanie - za wszelką cenę powstrzymał ich marsz! @PBędziesz musiał sprowadzić drewno, by zbudować z niego solidne okręty, oraz miedź do wyrobu broni.  Na szczęście dzięki wielkiemu zwycięstwu pod Kadesz Ramzesa II, ojca naszego ukochanego Meneptaha, groźni niegdyś Hetyci nie sprawiają już dziś kłopotów. Umocnij miasto i przygotuj swe lojalne oddziały na śmiertelny bój."
        }
    }
    message_mission_pelusium {
        id: 455,
        type: 3,
        size [40, 30]
        title {
            text: "Peluzjum",

        }
        subtitle {
            text: "Przepędź Asyryjczyków",

        }
        content {
            text: "@POd czasów ojca faraona Taharki, wielkiego Szabaki, który zjednoczył Górny i Dolny Egipt i pomógł w Palestynie naszym braciom uciskanym przez Asyrię, konflikt z okrutnymi  Asyryjczykami przybrał na sile.  Strzeż się!  Pachołkowie pogańskiego króla Asarhaddona znowu ruszyli na wyprawę wojenną i jak zwykle zwrócili swe oczy ku żyznym ziemiom Egiptu.  Nadeszła pora, byś rozsławił swe imię!  Twoim zadaniem jako namiestnika faraona w pogranicznym Peluzjum na skraju delty Nilu będzie odpieranie kolejnych ataków najeźdźców ze wschodu.   @PMusisz należycie wyszkolić swych żołnierzy i podjąć działalność handlową, by zapewnić im broń lub surowce do jej produkcji. @PDziałaj zdecydowanie!  Tylko taka potężna forteca może zagwarantować bezpieczeństwo Egiptowi.  Jeśli zdołasz się w niej utrzymać przez siedem lat, pokonamy Asyryjczyków.  Miłościwie panujący nam faraon Taharka, drugi syn Szabaki, będzie Cię obserwował!"
        }
    }
    message_mission_tanis_2 {
        id: 456,
        type: 3,
        size [40, 30]
        title {
            text: "Tanis",

        }
        subtitle {
            text: "Odrodzenie floty",

        }
        content {
            text: "@POd wielu pokoleń święte ziemie Egiptu cierpią pod okrutnymi rządami Persji. Potęga przeklętych Babilończyków nie jest już jednak tak wielka jak kiedyś.  Pochłonięci intrygami politycznymi w Grecji, nie zdołali zapobiec kilku powstaniom Egipcjan, którzy w końcu zaczęli zrzucać znienawidzone perskie jarzmo.  Tymczasem faraon Achorys dowiedział się, że Artakserkses II wysłał ku naszym brzegom flotę dowodzoną przez admirała Konona (greckiego lokaja na perskim żołdzie).  Mądry faraon uznał, że do powstrzymania tej inwazji niezbędne będzie stworzenie silnej egipskiej floty na Nilu.  Jako gubernator Tanisu przez następne dziesięć lat musisz zbudować solidne okręty i wyszkolić mężnych żołnierzy, którzy będą strzegli Egiptu na ziemi i wodzie. @PBędziesz musiał nawiązać kontakty handlowe z Engomi na Cyprze, by sprowadzać stamtąd najwyższej jakości drewno dla stoczni.  Z tego samego źródła możesz też uzyskać miedź. Szlak wiodący ku wyspie jest bardzo niebezpieczny, gdyż biegnie w pobliżu wybrzeży Lewantu, kontrolowanych przez naszych wrogów.  Aby uzupełnić swe dochody, możesz zaopatrywać faraona w towary potrzebne na jego dworze. @PPamiętaj, że w tych ciężkich czasach o fundusze jest bardzo trudno.  Żeby wygrać, musisz umiejętnie handlować, jak i dowodzić żołnierzami."
        }
    }
    message_mission_alexandria {
        id: 457,
        type: 3,
        size [40, 30]
        title {
            text: "Aleksandria",

        }
        subtitle {
            text: "Aleksander Wielki",

        }
        content {
            text: "@PWielki Aleksander, syn Filipa II Macedońskiego i pogromca Babilończyków, zaszczycił swą obecnością egipską ziemię.  Wraz z jego nadejściem uciekł w pośpiechu ostatni skorumpowany perski satrapa.  Złożywszy w Memfis ofiarę świętemu bykowi Apisowi, Aleksander został uznany za faraona.  To dzień radości dla wszystkich Egipcjan!  Przed wyruszeniem w drogę do wyroczni Ammona w oazie Siwi nasz przywódca postanowił założyć nowe miasto, które pewnego dnia mogłoby stać się stolicą jego rozległego imperium.  W swej nieskończonej mądrości na pierwszego burmistrza przyszłej metropolii wybrał Ciebie! @PWielki Aleksander chojnie przydzielił Ci środki na rozpoczęcie prac budowlanych i polecił usługi świetnego greckiego architekta Dinokratesa.  Kiedy powróci za dwanaście lat, spodziewa się zobaczyć kwitnące miasto - potęgę handlową, kulturalną i wojskową.  @PNasz przywódca znalazł nawet czas, by osobiście wytyczyć przebieg dwóch głównych arterii w swym mieście.  Ulica Baldachimowa będzie prowadzić dokładnie ze wschodu na zachód; druga, prostopadła do niej, połączy przylądek Lochias z jeziorem Mariut na południu. @PJako zaufany wykonawca projektu Aleksandra powinieneś jak najszybciej wybudować port i rozpocząć dochodowy handel.  Kupców na nasze towary nie powinno brakować, zwłaszcza na pszenicę, jęczmień, papirus i płótno.  Nie zapominaj jednak również o rozwijaniu kultury w mieście, a także zapewnieniu mu obrony przed wszelkiej maści złoczyńcami, którzy marzą o złupieniu Egiptu."
        }
    }
    message_mission_ptolemy_alexandria_2 {
        id: 458,
        type: 3,
        size [40, 30]
        title {
            text: "Aleksandria Ptolemeuszów",

        }
        subtitle {
            text: "Światło we mgle",

        }
        content {
            text: "@PDzieło Aleksandra Wielkiego nie zginęło. Choć jego doczesne szczątki spoczęły w aleksandryjskim mauzoleum, sama Aleksandria kwitnie.  Teraz Ty, Ptolemeusz I Soter, musisz kontynuować to, co rozpoczął szlachetny Aleksander.  W ciągu ledwo 30 lat od założenia nasze miasto wyrosło na prężny ośrodek handlowy, zaopatrujący okolicznych mieszkańców w potrzebną im żywność i luksusowe towary.  Aby zapewnić Aleksandrii dalszy rozwój gospodarczy, a zawijającym tu statkom bezpieczeństwo, zbuduj wielką latarnię na wyspie Faros, nieopodal wejścia do portu.  Jej światło będzie wskazywać drogę żeglarzom, by nie zbłądzili na pobliskie mielizny. @PNie mniej ważny od handlu jest też rozwój kulturalny i umysłowy aleksandryjczyków.  Pod Twoim przywództwem miasto może teraz stać się również intelektualną stolicą znanego świata.  Zbuduj wielką Bibliotekę i gromadź w niej dzieła sławnych myślicieli z bliska i daleka.  Do takiego wspaniałego ośrodka wiedzy i nauki uczeni będą ściągać zewsząd jak mrówki do miodu.   @PDo wzniesienia tych budowli trzeba będzie sprowadzić odpowiedni budulec, taki jak biały marmur.  Jego doskonałym źródłem jest Engomi na Cyprze.   @PNie zapomnij też o rozbudowie armii.  Czasy są niespokojne i raz po raz wybuchają jakieś konflikty. Być może będzie trzeba wysłać żołnierzy na odległe rubieże, by strzegli interesów Egiptu i bronili jego honoru."
        }
    }
    message_mission_maritis_2 {
        id: 459,
        type: 3,
        size [40, 30]
        title {
            text: "Maritis",

        }
        subtitle {
            text: "Cezar i Kleopatra",

        }
        content {
            text: "@PZ każdym dniem rośnie potęga cesarstwa rzymskiego i poszerzają się jego granice.  Echa walki o władzę w Rzymie dotarły i do naszego odległego kraju.  Po niedawnym zabójstwie Pompejusza na egipskiej ziemi Juliusz Cezar przejął niepodzielnie kontrolę nad potężnymi rzymskimi legionami i skierował swój wzrok ku bogactwom Egiptu. Jego uwagę zwróciła też nasza mądra i piękna królowa Kleopatra VII, córka Ptolemeusza XII. Cezar chce przy jej pomocy jeszcze bardziej umocnić wpływy Rzymu w Egipcie, ale i sprytna Kleopatra planuje wykorzystać Cezara dla wzmocnienia swej dynastii. @PPrzybycie Cezara i jego niepopularnych Rzymian doprowadziło do buntu mieszkańców Aleksandrii.  Tłum, podburzony przez młodszego brata Kleopatry, Ptolemeusza XIII, otoczył Cezara i jego ludzi w królewskiej dzielnicy miasta.  Na ulicach wybuchły zacięte walki, które pochłonęły wiele ofiar. Aby zapewnić sobie drogę ucieczki przez morze, Cezar nakazał spalić egipską flotę stojącą na kotwicy w aleksandryjskim porcie.  Niestety, od ognia zajęła się także część magazynów na brzegu, w wyniku czego spłonęły ogromne ilości papirusowych zwojów należących do Biblioteki.   @PNa odsiecz Cezar wezwał też z Syrii wiernego Mitradatesa i jego wojska. Ten, zdobywszy pograniczną twierdzę Peluzjum, pospieszył w stronę Aleksandrii, obchodząc łukiem deltę Nilu, by podejść do miasta od południowego wschodu. Jego przednie oddziały obozują już nieopodal wioski Maritis na wschodnim brzegu jeziora Mariut, przygotowując się do pokonania ostatniego etapu podróży.  @PNieszczęsny Ptolemeusz XIII dowiedział się, że nadciąga pomoc dla Cezara i na czele swej znacznie liczniejszej armii wyruszył z Aleksandrii na południowy wschód.  Zapowiada się rozstrzygająca bitwa nad jeziorem Mariut.  Czy jako dowodzący rzymskimi legionami Mitradates potrafisz pokonać buntowników Ptolemeusza i przedrzeć się do uwięzionych w mieście Cezara i Kleopatry?  Ich los spoczywa w Twoich rękach."
        }
    }
    message_mission_cleopatra_alexandria_2 {
        id: 460,
        type: 3,
        size [40, 30]
        title {
            text: "Aleksandria Kleopatry",

        }
        subtitle {
            text: "Dziedzictwo królowej",

        }
        content {
            text: "@PŚmierć Cezara, zasztyletowanego przez nikczemnych spiskowców, pogrążyła rzymskie imperium w chaosie, a Ciebie, Kleopatro, w wielkiej żałobie.  Odszedł Twój ukochany, nauczyciel, powiernik i potężny sojusznik.  Na swego następcę wyznaczył Oktawiana, adoptowanego nastoletniego wnuka swej siostry, ale nominalnie głową państwa został bardziej doświadczony Marek Antoniusz, pełniący dotąd funkcje konsula.  W testamencie Cezar nie wspomniał ani słowem o synu, jakiego mu urodziłaś, Ptolemeuszu Cezarze, zwanym Cezarionem. Pragnąc zapewnić bezpieczeństwo sobie i dziecku oraz, rzecz jasna, zachować władzę w Egipcie, wyruszyłaś z Rzymu do Aleksandrii.  @PMimo tylu mil dzielących Cię od Rzymu nie możesz uciec od tamtejszych krwawych intryg.  Potężni politycy wciąż walczą o władzę. Twoje poparcie i dostęp do bogactw Egiptu byłyby wielkim atutem dla każdej ze stron konfliktu.  Sojusz ze zwycięską frakcją będzie miał kluczowe znaczenie: jeśli postawisz na tych, którzy przegrają, Egipt może upaść.  Niedawno miała miejsce dramatyczna bitwa pod Filippi, gdzie Marek Antoniusz rozgromił siły Brutusa i Kasjusza. Wraz z Oktawianem i Lepidusem zawarł triumwirat, który wspólnie rządzi imperium, przy czym Antoniuszowi przypadła jego wschodnia część z Egiptem. @PWkrótce po bitwie Marek Antoniusz wezwał Cię do Tarsu w Azji Mniejszej, byś mu wyjaśniła, dlaczego zwlekasz z udzieleniem mu poparcia.  Zignorowałaś to wezwanie, bo nie jesteś niczyim pieskiem przybiegającym na każde zawołanie. Lepiej niż ktokolwiek inny wiesz również, że z Rzymianiami bezpieczniej spotykać się na własnym terenie i na własnych warunkach. @PTak więc, Kleopatro, powróciłaś do Aleksandrii i do Egiptu.  Czas zająć się rozbudową tego wspaniałego miasta, założonego przez Aleksandra Wielkiego, którego grobowiec wciąż odwiedzają tłumy pielgrzymów.  Tutejsza Biblioteka nadal ściąga uczonych z całego świata, a cudowna latarnia morska na wyspie Faros rozświetla drogę żeglarzom płynącym przez zdradzieckie wody ku aleksandryjskiemu portowi.  Możesz teraz uczynić miasto jeszcze piękniejszym, budując w nim na cześć swego dawnego ukochanego i syna, którego mu urodziłaś, olbrzymie Cezareum. Zadbaj też o własną przyszłość, wznosząc drugie mauzoleum dla samej siebie, w którym potomni będą Cię czcić, gdy odejdziesz w zaświaty.   @PKiedy Marek Antoniusz wyśle do Ciebie następne zaproszenie, może uczyni to nieco bardziej taktownie?"
        }
    }
    message_mission_actium_2 {
        id: 461,
        type: 3,
        size [40, 30]
        title {
            text: "Akcjum",

        }
        subtitle {
            text: "Antoniusz i Kleopatra",

        }
        content {
            text: "@PSzlachetna królowo Kleopatro VII, żono Cezara, a teraz Marka Antoniusza, przyszłość Egiptu spoczywa w Twoich rękach, te zaś w rękach Rzymianina, który pragnie zdobyć władzę w rzymskim imperium.   @PPotrzebując nieprzebranych bogactw Egiptu, ale także Twej miłości i oddania, Antoniusz zgodził się na ślub. Niestety, wieści o tym związku wywołały skandal w Rzymie!  Jak dobrze wiedziałaś, Antoniusz był wciąż mężem Oktawii, siostry Oktawiana, prawowitego następcy Cezara i współwładcy rzymskiego imperium. Ta poligamia wzburzyła dotychczasowego sojusznika. Zdaniem Oktawiana Antoniusz nie tylko splamił honor jego siostry i rodu Cezara, ale także całego Rzymu.  Chcąc zmyć hańbę i ostatecznie rozstrzygnąć walkę o władzę w Rzymie, Oktawian wyzwał Twego kochanka Antoniusza, by stanął do walki.  Wspierany przez Ciebie i egipską flotę,  Antoniusz rozbił obóz niedaleko greckiego Akcjum.  W miejscu tym znajduje się świetny port, mogący dać schronienie wielu Twoim okrętom.   @PMusisz szybko rozbudować swe wojska, a zwłaszcza flotę. Oktawian przysiągł powrócić we wrześniu 31 roku. @PLos Twój i Marka Antoniusza, a także Egiptu i Rzymu, znowu zależy od sprawności i męstwa żołnierzy."
        }
    }
    message_mission_deir_el_medina {
        id: 462,
        type: 3,
        size [40, 30]
        title {
            text: "Deir el-Medina",

        }
        subtitle {
            text: "Pierwszy grobowiec",

        }
        content {
            text: "@PPo wielu wspaniałych zwycięstwach na odległych polach bitewnych w obronie Egiptu i jego ludu faraon Totmes uznał, że nadeszła już pora, by zacząć przygotowania do podróży w zaświaty.  W tym celu polecił Ci jak najszybsze przystąpienie do budowy grobowca.  Załóż na zachodnim brzegu Nilu wieś, w której będą mogli zamieszkać robotnicy.  W skałach na zachód od wsi wybierz odpowiednie miejsce pod grobowiec.  Do wykuwania komór będziesz potrzebował wykwalifikowanych kamieniarzy, a do wykonywania ozdób i malowideł utalentowanych artystów.   @PRobotnikom pracującym pod ziemią będzie potrzebne światło, dlatego musisz także zbudować warsztat produkujący dla nich lampy, który trzeba będzie zaopatrywać w gliniane naczynia i olej.  Nie zapomnij też o uprawach henny niezbędnej malarzom do uzyskania pięknych kolorów."
        }
    }
    message_mission_tutankhamun_valley_2 {
        id: 463,
        type: 3,
        size [40, 30]
        title {
            text: "Tutenchamon w Dolinie",

        }
        subtitle {
            text: "Śmierć Tutenchamona",

        }
        content {
            text: "@PNaszego ukochanego młodego faraona Tutenchamona dotknęło straszliwe nieszczęście!  Okrutny los przerwał jego tak świetnie się zapowiadające panowanie.  Z powodu tej nieoczekiwanej, przedwczesnej śmierci musisz dopilnować, by robotnicy w Deir el-Medina dołożyli wszelkich starań przy budowie kolejnej  królewskiej komnaty wiecznego spoczynku.  Grobowiec musi zostać zaopatrzony we wszystko, co będzie potrzebne Tutenchamonowi podczas podróży w zaświaty i gotów na przyjęcie jego szczątków w ciągu kilku bardzo krótkich lat.  Szybkość ma tu podstawowe znaczenie!"
        }
    }
    message_mission_seti_valley_2 {
        id: 464,
        type: 3,
        size [40, 30]
        title {
            text: "Seti w Dolinie",

        }
        subtitle {
            text: "Grobowiec dla faraona",

        }
        content {
            text: "@PNasz najpotężniejszy faraon Seti, syn Ramzesa I, ogłosił, że pragnie już teraz rozpocząć przygotowania do swej podróży w zaświaty.  W tym celu rozpoczniesz budowę jego grobowca w Dolinie Królów.  Niech Twoi robotnicy nie szczędzą wysiłków.  Zadbaj o to, by po zakończeniu budowy nic przez długie lata nie było w stanie rywalizować z grobowcem pod względem kunsztu wykonania. @PPodczas prac budowlanych musisz też podjąć odpowiednie działania przeciwko świętokradcom!  Ostatnio pojawiły się doniesienia o bandach chciwych rabusiów, którzy okradając grobowce zakłócają spokój zmarłych faraonów.  Biada Ci, jeśli pozwolisz, by ktokolwiek sprofanował w ten sposób ktoryś z grobowców w Dolinie Królów."
        }
    }
    message_mission_sumur_2 {
        id: 465,
        type: 3,
        size [40, 30]
        title {
            text: "Sumur",

        }
        subtitle {
            text: "Ziemie Lewantu",

        }
        content {
            text: "@PChwała królewskiemu gubernatorowi, regentowi Lewantu i lojalnemu poddanemu naszego faraona, syna boga Ra.  Jakież to szczęście, że żyjemy w czasach, kiedy władza Egiptu sięga od najdalszych rubieży Nubii po wybrzeża Lewantu.  Nieskończona jest mądrość naszego nowego faraona, najczcigodniejszego Ramzesa II. W swej bezgranicznej łaskawości powierzył Ci on we władanie tę piękną ziemię, będącą dziś częścią egipskiego imperium.  @PRegion ten, choć wciąż jeszcze niebezpieczny, ma wiele bogactw, które czekają na eksploatację.  Na zielonych pagórkach rosną wysokie lasy dające znakomite drewno, które doskonale nadaje się na rydwany i budulec.  Tu i ówdzie kryją się złoża miedzi, bardzo przydatne do wyrobu broni.  Drewno i miedź, tak rzadkie w naszej ojczyźnie, na pewno zostaną tam powitane z radością.  Musisz zatem założyć prężny port handlowy, przez który dobra te popłyną szerokim strumieniem. Faraon i egipski lud nie zapomną Ci tego.  @PAle uważaj!  Dopilnuj, by Twoi zaufani żołnierze byli wyposażeni w szybkie rydwany i dobrą broń, gdyż Hetyci, choć pokonani przez Setiego, ojca naszego faraona, są nadal groźni i mogą spróbować rzucić nam wyzwanie.  Silne oddziały wojska stacjonujące na tych nowych terenach mogą się okazać niezbędne do tłumienia powstań i na pewno przydadzą nam się w przyszłości. @PFaraon Ramzes II życzy też sobie, byś wzniósł tu obelisk na jego cześć, który by przypominał tutejszym mieszkańcom, komu mają teraz składać hołdy."
        }
    }
    message_mission_qadesh_2 {
        id: 466,
        type: 3,
        size [40, 30]
        title {
            text: "Kadesz",

        }
        subtitle {
            text: "Bitwa pod Kadesz",

        }
        content {
            text: "@PKraj Amorytów, niedaleko wybrzeży Lewantu, drży przed potęgą Twoich legionów, błogosławiony faraonie.  Ziemie te słyną z rzadkich kamieni, ale i mieszkańcy są tu bardzo skorzy do buntów. Hetyci pod wodzą nikczemnego króla Muwatallisa raz jeszcze próbują odebrać nam tę krainę.  Pojmani szpiedzy twierdzą, że jego bandy są jeszcze daleko na na północy i nie stanowią zagrożenia.  Ale czy można w to wierzyć?  Rozważny wojownik nie odkłada w bitwie swej tarczy.   @PAby zadać kłam plotkom o rebelii, przybyłeś, nasz najłaskawszy faraonie, Ramzesie II, synu boga Ra, do warownego miasta Kadesz.  Na jego obrzeżach obozują już dwa z Twoich groźnych oddziałów rydwanów. To jeszcze nie wszystko.  Do dyspozycji masz też innych weteranów, a mianowicie doświadczonych żołnierzy, którzy niedawno walczyli pod Sumur.  Ale uważaj!  Sięgnij po te najwartościowsze oddziały dopiero wtedy, kiedy naprawdę zajdzie taka potrzeba. Rozważny wojownik zawsze bowiem trzyma w odwodzie zaufanych żołnierzy, na których może się oprzeć w razie ostateczności. @PPo rozbiciu tych żałosnych wrogów będziesz musiał ożywić kulejącą gospodarkę Kadeszu, by i ona przyczyniała się do rozwoju potęgi Egiptu.  Gromadź drogocenne kamienie i wynajmij najlepszych jubilerów, którzy będą produkować biżuterię dla lojalnych poddanych faraona. Popyt na luksusowe towary rzadkiej piękności na pewno będzie ogromny!"
        }
    }
    message_mission_abu_simbel_2 {
        id: 467,
        type: 3,
        size [40, 30]
        title {
            text: "Abu Simbel",

        }
        subtitle {
            text: "Kolosy z Abu Simbel",

        }
        content {
            text: "@PCały kraj sławi naszego faraona, Ramzesa II.  Aby pamięć o jego panowaniu ngdy nie zaginęła, w Nubii ma powstać wielki pomnik i świątynia ku jego czci. Faraon osobiście wybrał najlepsze miejsce pod budowę. W Abu Simbel na zachodnim brzegu Nilu będziesz nadzorował robotników rzeźbiących w różowym piaskowcu cztery potężne posągi naszego władcy.  Powierzchnię pomnika, wykutego w litej skale, ozdobią przedstawienia bohaterskich czynów faraona podczas zwycięskiej bitwy pod Kadesz, które będą też przypominać Nubijczykom o potędze Egiptu. Choć bowiem w Nubii nie brak złóż złota i drogocennych kamieni, tamtejszy lud nie chce się pogodzić z egipskim panowaniem.  Dlatego musisz być zawsze gotów do obrony i wystawienia oddziałów na każde żądanie faraona. @PMożesz stąd wysyłać w inne rejony królestwa piaskowiec oraz inne cenne towary.  Trudno tu natomiast o drewno, potrzebne na budowę gigantycznych rusztowań wokół rzeźb, trzeba więc będzie nawiązać kontakty handlowe, by móc sprowadzać  ten materiał."
        }
    }
    message_mission_ramses_valley_2 {
        id: 468,
        type: 3,
        size [40, 30]
        title {
            text: "Ramzes w Dolinie",

        }
        subtitle {
            text: "Niezrównany grobowiec",

        }
        content {
            text: "@PMinęło już wiele wspaniałych lat, od kiedy nasz faraon, najłaskawszy Ramzes II, oddziedziczył władzę w państwie po swym ojcu, Setim I.  Z błogosławieństwem Ra jego panowanie będzie jeszcze trwało długo.  Mimo to nadeszła już pora, by zacząć mu przygotowywać miejsce wiecznego spoczynku.  Nasz władca zażyczył sobie od architektów grobowca, który by przyćmił wszystkie dotąd zbudowane, nie wyłączając grobowca jego ojca.  Twoim zadaniem jest spełnić wolę faraona. @PUważaj jednak!  Część robotników i niewolników, tak tutaj, jak i w Dolnym Egipcie, burzy się przeciwko prawowitej władzy, dając posłuch pewnemu człowiekowi, który kiedyś wychował się na dworze naszego faraona. Buntownicy grożą, że zwrócą się do swego Boga i przy jego pomocy wymuszą na nas ustępstwa.  Kapłani rozważają, na ile poważne są owe groźby, ale oczekując na ich werdykt, rozsądniej będzie przygotować się na każdą ewentualność."
        }
    }
    message_mission_henna {
        id: 469,
        
        size [30, 20]
        image {
            id: 1008,
            pos [15, 15]
        }
        title {
            text: "Henna",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Od ponad trzech tysięcy lat różne ludy wykorzystują krzewy henny jako źródło barwnika. Henna (której łacińska nazwa brzmi Lawsonia inermis) należy do rodziny krwawnicowatych, a pochodzi z północnej Afryki i Bliskiego Wschodu. Z jej liści i gałązek po rozgnieceniu otrzymuje się pomarańczowo-czerwony barwnik, który - odpowiednio użyty - nadaje się do barwienia włosów, paznokci i skóry. Do dziś hennę powszechnie stosuje się podczas wielu rytuałów religijnych i uroczystości pogrzebowych w Azji, Afryce i na Bliskim Wschodzie. Jest ona również podstawową substancją używaną do wykonywania popularnych „zmywalnych tatuaży” oraz głównym składnikiem rozmaitych farb do włosów."
        }
    }
    message_mission_paint_maker {
        id: 470,
        
        size [30, 28]
        title {
            text: "Farbiarnia",
        }
        content {
            text: "Do funkcjonowania farbiarni niezbędne są dostawy @469henny. Rozgniecione liście i łodygi tej rośliny służą do produkcji rozmaitych barwników potrzebnych do wyrobu farb. Hennę uprawia się na @91plantacjach&henny bądź sprowadza @47szlakami&handlowymi.  @PPo zapewnieniu farbiarni siły roboczej, dróg dojazdowych oraz dostaw henny farbiarze rozpoczynają produkcję farby. Gotowa farba będzie dostarczana do @4magazynu, a potem używana przez @363rzemieślników do wykonywania malowideł w @478królewskich&grobowcach.  @PZe względu na nieprzyjemne zapachy i hałasy farbiarnie nie są @56atrakcyjnym&sąsiedztwem. @L@LKliknij @472tutaj, aby dowiedzieć się czegoś więcej o produkcji farb w starożytnym Egipcie."
        }
    }
    message_illness_video {
        id: 471,
        type: 2,
        
        size [30, 20]
        title {
            text: "Choroba",
        }
        video {
            text: "smk\\sick.smk"
        }
    }
    message_history_artisans {
        id: 472,
        
        size [30, 20]
        image {
            id: 1004,
            pos [15, 15]
        }
        title {
            text: "Rzemieślnicy",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Artystów rzemieślników zatrudniano do ozdabiania większości budowli starożytnego Egiptu, ale swój niepospolity talent najwspanialej udowodnili w grobowcach w @475Dolinie&Królów z czasów Nowego Królestwa. Praktycznie każdy centymetr kwadratowy wewnętrznych ścian i sufitów tych podziemnych komór sławił eleganckimi hieroglifami i innymi rysunkami wielkość zmarłego. @PÓwcześni artyści znakomicie operowali detalem, ale mieli do dyspozycji dość ograniczoną paletę barw, do nakładania których posługiwali się naturalnymi pędzelkami z @94trzciny lub włókien drzew, na przykład palm. Farby często przygotowywali wcześniej w niewielkich warsztatach, gdzie wyrabiano je z roślin (takich jak @469henna) i rozmaitych sproszkowanych substancji (węglan wapnia, węgiel drzewny, tlenek żelaza, realgar, aurypigment, azuryt, malachit), wiązanych na przykład żywicą lub klejem zwierzęcym. @PWykonanie kolorowej płaskorzeźby składało się z kilku etapów i wymagało współpracy różnych wyspecjalizowanych rzemieślników. Najpierw na świeżo otynkowanej ścianie rysowano na czerwono zarysy kompozycji. Tynk składał się @92gliny wymieszanej z wodą i białym barwnikiem. Potem mistrz poprawiał rysunek, zwykle na czarno. Następnie artysta malarz dodawał szczegóły, które miały ułatwić pracę rzeźbiarzowi. Gotową płaskorzeźbę pokrywano równomiernie farbą. Na koniec inny malarz uzupełniał całość o drobne detale, takie jak zarysy czy szczegóły wnętrz."
        }
    }
    message_building_lamp_maker {
        id: 473,
        
        size [30, 28]
        title {
            text: "Lampiarnia",
        }
        content {
            text: "Aby wykonać lampę, lampiarz musi mieć gliniane naczynie i trochę oliwy (w charakterze paliwa). Robotnicy potrzebują lamp podczas wykuwania i ozdabiania @478grobowców&królewskich. Gliniane naczynia dostarcza @1garncarnia, można je też sprowadzić od @47partnera&handlowego. @476Oliwę można wyłącznie sprowadzić od @47partnera&handlowego.  @PLampiarni niezbędny jest dojazd oraz pobliskie źródło siły roboczej. Mając zapewnione gliniane naczynia i oliwę, lampiarz niezwłocznie przystąpi do produkcji lamp niezbędnych do rozświetlania ciemności wewnątrz @478grobowców&królewskich. @PLampiarnie negatywnie wpływają na @56atrakcyjność danego miejsca, dlatego nie należy ich umieszczać zbyt blisko domów mieszkalnych. @L@LKliknij @474tutaj, aby dowiedzieć się czegoś więcej o lampach w starożytnym Egipcie."
        }
    }
    message_history_lamps {
        id: 474,
        
        size [30, 20]
        image {
            id: 1003,
            pos [15, 15]
        }
        title {
            text: "Lampy",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Starożytni Egipcjanie produkowali niewielkie ceramiczne lampy, w których palili naturalną @476oliwę lub tłuszcz zwierzęcy. Dostarczały one światła rzemieślnikom pracującym w głębokich podziemnych grobowcach."
        }
    }
    message_history_valley_of_the_kings {
        id: 475,
        
        size [30, 20]
        image {
            id: 1011,
            pos [15, 15]
        }
        title {
            text: "Dolina Królów",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "@PDolina Królów pełniła funkcje nekropolii faraonów przez pięć stuleci, mniej więcej w latach 1539-1075 p.n.e. Pochowano w niej między innymi Totmesa I, Tutenchamona i Ramzesa Wielkiego (Ramzesa II).  Nad Doliną, położoną na zachodnim brzegu Nilu na wysokości compleksu świątynnego w Tebach, wznosi się góra el-Qurn o kształcie niemal idealnej piramidy, która każdego dnia przed zachodem słońca otrzymuje ostatnie błogosławieństwa od boga Ra.  Pomiędzy Doliną a Nilem znajdują się królewskie mauzolea ku czci tych faraonów, którzy spodziewali się wieść pośmiertne życie w grobowcach w Dolinie.  W pobliskiej wsi Deir el-Medina mieszkały setki robotników z rodzinami. @PRobotnicy różnych specjalności przygotowywali królewskie grobowce.  Kamieniarze wycinali stopnie i korytarze w wapiennych urwiskach. Ściany wielkich podziemnych komór o sufitach wspartych na specjalnie pozostawionych kamiennych filarach wygładzano i pokrywano tynkiem, a następnie artyści rzemieślnicy zdobili je płaskorzeźbami i malowidłami, które miały pomóc faraonowi odnaleźć się w zaświatach.  Zmarłego władcę umieszczano w sarkofagu i zamurowywano wraz z kosztownościami odpowiadającymi jego boskiemu statusowi.  Owe cenne przedmioty często przyciągały rabusiów - niekiedy wręcz tych samych ludzi, których zadaniem było pilnowanie grobowca. @PEuropejscy archeolodzy odkryli zapomnianą Dolinę Królów w początkach XIX wieku. W 1922 roku Howard Carter dotarł do zamurowanego i nietkniętego przez rabusiów grobowca Tutenchamona, w którym znalazł liczne skarby, w tym złoty sarkofag.  W ciągu setek lat wzbierająca okresowo woda wypełniła wiele grobowców mułem i śmieciami, dlatego z dużym prawdopodobieństwem można przypuszczać, że w Dolinie Królów nadal znajdują się nieodkryte jeszcze podziemne tunele - a może i komory grobowe."
        }
    }
    message_history_oil {
        id: 476,
        
        size [30, 20]
        image {
            id: 1009,
            pos [15, 15]
        }
        title {
            text: "Oliwa",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Większość substancji oleistych używanych przez starożytnych Egipcjan sprowadzano z Grecji, Cypru i Fenicji. Miały one rozmaite zastosowania, między innymi w kuchni oraz jako paliwo w @474lampach. Uzyskiwano je z podobnych źródeł jak dziś: z ziaren sezamu, siemienia lnianego, oliwek i naturalnych tłuszczów zwierzęcych."
        }
    }
    message_figure_tomb_robber {
        id: 477,
        
        size [30, 28]
        title {
            text: "Rabuś grobowców",
        }
        content {
            text: "@PGdzie grobowiec, tam i skarby! Rabuś to typ przestępcy, który podobnie jak złodziej pojawia się, kiedy @39sentyment&do&miasta osiąga bardzo niską wartość - ale tylko jeżeli w danej misji znajduje się przynajmniej jedna budowla wymagająca zapasów dla zmarłego (a ich część została już dostarczona na miejsce).  Rabuś może się także pojawić, by splądrować grobowiec 'przeniesiony' z poprzedniej misji.  Okradane budowle to grobowce królewskie, mauzolea, piramidy i mastaby.  W odróżnieniu od zwykłych @36przestępców, rabuś grobowców może pojawić się w grze w związku z wydarzeniem, nad którym gracz nie ma żadnej kontroli, na przykład najazdem obcych wojsk.  @PRabuś ma jeden cel:  pozbawić pogrążonego w wiecznym śnie faraona bogactw i skarbów złożonych w jego grobie, by służyły mu w zaświatach. Aby tego dokonać, musi niepostrzeżenie dostać się do wnętrza grobowca.  Jeśli po drodze natknie się ma oficera policji lub żołnierzy, zazwyczaj zostaje cicho i skutecznie 'zatrzymany' (wyjątkowo chytry rabuś potrafi niekiedy uciec!). Jeśli jednak uda mu się dotrzeć do grobowca, wyniesie z niego przedmioty przeznaczone dla zmarłego, co poważnie odbije się na @23notowaniach&królestwa - któż w końcu chciałby być rządzony przez kogoś, kto nie potrafi zapobiec profanacji grobów własnych przodków?  Jeśli splądrowana zostanie budowla przeniesiona z poprzedniego scenariusza, nie giną z niej zapasy przeznaczone dla zmarłego, ale za to notowania królestwa spadają podwójnie. @PUważaj! Jeśli jakiś rabuś zdoła skraść zapasy dla zmarłego, każdy skradziony przedmiot trzeba będzie uzupełnić przed zakończeniem misji. @L@LAby dowiedzieć się czegoś więcej o starożytnych egipskich grobowcach w Dolinie Królów, kliknij @475tutaj.  @LAby dowiedzieć się czegoś więcej o przestępcach, kliknij @36tutaj."
        }
    }
    message_building_royal_burial_tomb {
        id: 478,
        
        size [30, 28]
        title {
            text: "Grobowiec Królewski",
        }
        content {
            text: "@PW okresie Nowego Królestwa starożytni Egipcjanie zaczęli chować zmarłych faraonów i innych możnowładców w coraz bardziej okazałych grobowcach wykuwanych w litej skale w niemal niedostępnej dolinie otoczonej wysokimi urwiskami, nad którą wznosi się góra el-Qurn.  Z powodu dużej liczby pochowanych tu faraonów nekropolię tę nazwano z czasem Doliną Królów. @PAby móc przystąpić do budowy królewskiego grobowca, najpierw trzeba wybrać odpowiednie miejsce.  W tym celu z menu Budowle religijne: Lista monumentów wybierz '[wielkość] grobowiec królewski'.  Pojawi się duży zarys budowli. Grobowce królewskie można budować wyłącznie w skałach, za wyjątkiem niewielkiej 'zakładki' stanowiącej wejście, którą trzeba umieścić na zwykłym terenie. (W znalezieniu odpowiedniej lokalizacji pomaga wyłączenie klawiszem 'H' opcji pokazywania skał; jego powtórne wciśnięcie przywraca opcję.)  Przesuwany po mapie zarys będzie miał kolor albo zielony, albo częściowo czerwony.  Nawet jeden czerwony romb oznacza, że dana lokalizacja jest nieodpowiednia.  Zarysem trzeba przesuwać po skałach tak długo, aż cały będzie zielony, co wskazuje, że dane miejsce nadaje się pod budowę grobowca.  Lokalizację należy wówczas potwierdzić kliknięciem myszki. @PPo wybraniu odpowiedniego miejsca trzeba znaleźć @363kamieniarzy, którzy wykują komory grobowca w litej skale. Przedtem jednak należy jeszcze zapewnić im stałe dostawy lamp.  Lampy produkuje @473lampiarnia, można je też sprowadzać od @47partnera&handlowego, z dostawą bezpośrednio do grobowca.  Kiedy kamieniarze zakończą pracę, ich miejsce zajmują wykwalifikowani @363rzemieślnicy, których zadaniem jest wykonanie tynków i malowideł na ścianach. Rzemieślnikom trzeba zapewnić @92glinę do tynkowania oraz farbę z @470farbiarni. Oba te materiały są dostarczane do cechu rzemieślników, a stamtąd do grobowca. @PKliknięciem prawego przycisku myszki na grobowcu królewskim można odwiedzić @369kierownika&budowy, by sprawdzić, jak postępują prace. @LKliknij @475tutaj, aby dowiedzieć się czegoś więcej o Dolinie Królów i znajdujących się w niej królewskich grobowcach."
        }
    }
    message_building_zoo {
        id: 479,
        
        size [30, 28]
        title {
            text: "Zoo",
        }
        content {
            text: "Zoo wymaga drogi dojazdowej, pracowników do opiekowania się zwierzętami oraz dostaw @89słomy i @359mięsa na pożywienie. Słomę można uzyskać z upraw zboża, natomiast mięso zapewniają myśliwi, bądź też można je sprowadzać, uruchamiając @47szlak&handlowy. @PDzięki @28nadzorcy&rozrywek można sprawdzić, ile ogrodów zoologicznych znajduje się w mieście, a przy pomocy widoku rozrywki zobaczyć, które domy mają dostęp do zoo. @PMimo rozmaitych atrakcji oferowanych przez zoo, mieszkańcy nie lubią, kiedy znajduje się ono zbyt blisko ich domów, gdyż dla kulturalnych Egipcjan ryki i smród dzikich zwierząt są nader odpychające. Kliknij @56tutaj, aby dowiedzieć się czegoś więcej na temat atrakcyjności. @L@LAby dowiedzieć się czegoś więcej o ogrodach zoologicznych w starożytnym Egipcie, kliknij @480tutaj."
        }
    }
    message_history_zoo {
        id: 480,
        
        size [30, 20]
        image {
            id: 1005,
            pos [15, 15]
        }
        title {
            text: "Zoo",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Starożytni Egipcjanie lubili rzeczy zabawne i niezwykłe, a tych na pewno nie brakowało w zoo. W miarę jak rosła potęga Egiptu i jego wpływy na kilku kontynentach, wielu faraonów otrzymywało często w charakterze darów od władców oddległych krain osobliwe i egzotyczne zwierzęta. Zwierzęta te pokazywano faraonowi, a potem trzymano w specjalnych ogrodach zoologicznych usytuowanych zawsze niedaleko jego pałacu. Pierwsze ogrody tego typu powstały w Egipcie przede wszystkim dla rozrywki, a dopiero później zaczęto w nich prowadzić obserwacje naukowe. Ogród zoologiczny i botaniczny znajdował się podobno na terenie Biblioteki Aleksandryjskiej."
        }
    }
    message_history_alexandria_and_its_library {
        id: 481,
        
        size [30, 20]
        image {
            id: 1001,
            pos [15, 15]
        }
        title {
            text: "Biblioteka Aleksandryjska",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Zakładając w 331 roku p.n.e. u ujścia Nilu nowe miasto, Aleksander Wielki marzył o stworzeniu wielkiego ośrodka handlu i kultury w basenie Morza Śródziemnego. Wystarczyło niecałe 50 lat, by Aleksandria wyrosła na kwitnącą metropolię i ważny port, sławny w znacznej dzięki wspaniałej bibliotece.  @PWkrótce po przedwczesnej śmierci Aleksandra w 323 roku p.n.e. jego olbrzymie imperium rozpadło się na trzy części. Jeden z jego najbliższych przyjaciół i najzdolniejszych dowódców, Ptolemeusz, który był wówczas faktycznym gubernatorem Egiptu, został faraonem (jako Ptolemeusz I Soter) i podtrzymał grecką obecność w tym kraju. To on kazał zawrócić z drogi zdążający do Macedonii orszak pogrzebowy i sprowadził szczątki Aleksandra do Aleksandrii.  @PPierwsi Ptolemeusze, choć cenili sobie luksus, dbali także o rozwój kultury w swym mieście i całym kraju. Aleksandria, nowa stolica Egiptu, była już wówczas głównym ośrodkiem handlowym znanego świata, a teraz miała też stać się najważniejszym ośrodkiem naukowym. W tym celu wzniesiono wielką Bibliotekę Aleksandryjską, która jako pierwsza w historii zaczęła gromadzić owoce rozważań i badań uczonych. Genialni starożytni myśliciele stworzyli tu podstawy astronomii, geografii, nauki o literaturze, matematyki, medycyny i fizyki. To tutaj Euklides napisał pierwszy podręcznik geometrii, a Eratostenes zmierzył dokładnie promień Ziemi, dowodząc, że do Indii można by także dopłynąć z Hiszpanii na zachód. @PPtolemeusze poświęcili wiele czasu i starań, a także znaczną część swego bogactwa, by zdobyć egzemplarze każdego ważniejszego rękopisu. Wydali nawet dekret, na mocy którego przeszukiwano każdą karawanę i statek kupiecki docierający do Aleksandrii, sprawdzając, czy nie wiezie jakichś materiałów naukowych. Każdą znalezioną mapę i zwój przekazywano do biblioteki, gdzie były kopiowane przez skrybów. W ten sposób zebrano ponad 700.000 dokładnie skatalogowanych zwojów papirusowych, wśród których nie brakowało zaginionych dziś arcydzieł sztuki, literatury i nauki, takich autorów jak Homer, Arystoteles, Sofokles, Ajschylos czy Eurypedes.  @PDziałalność biblioteki nie ograniczała się jednak tylko do gromadzenia dzieł piśmiennictwa. Na jej terenach znajdował się także ogród botaniczny i muzeum, czyli świątynia dziewięciu greckich muz (bogiń nauki i sztuki). Wzdłuż zasłoniętej bujną roślinnością palisady można było się przejść do zoo, w którym na pewno trzymano wiele egzotycznych zwierząt. W cieniu kolumn chętnie spacerowali uczeni i myśliciele.  @POkoliczności zniszczenia Biblioteki Aleksandryjskiej nie są dokładnie znane. Znaczna część bezcennych rękopisów spłonęła w pożarze, kiedy Juliusz Cezar kazał podpalić okręty brata Kleopatry VII. W IV wieku n.e., kiedy umacniały się wpływy chrześcijaństwa, większość ocalałych manuskryptów zniszczono, by pozbyć się reliktów pogaństwa i herezji. Resztę spalili Arabowie, kiedy w 640 roku n.e. dotarli do niemal pustego już miasta. Spośród 123 sztuk Sofoklesa w zbiorach biblioteki, do dziś zachowało się tylko siedem."
        }
    }
    message_history_caesareum {
        id: 482,
        
        size [30, 20]
        image {
            id: 1002,
            pos [15, 15]
        }
        title {
            text: "Cezareum",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "Budowę Cezareum rozpoczęła Kleopatra VII. Pierwotnie składało się ono z niedużej świątyni lub ołtarza pośrodku kompleksu, gdzie prawdopodobnie zamierzano zapoczątkować kult Marka Antoniusza. Jednak po samobójstwie jego i Kleopatry budowlę dokończył ich rywal, Oktawian August, który uczynił zeń miejsce kultu własnej osoby. Przez stulecia we wschodniej części portu w Aleksandrii stały dwa obeliski (nazywane potocznie igłami Kleopatry, mimo że nie miała ona z nimi nic wspólnego). Przetransportowane na rozkaz Oktawiana z Heliopolis, wskazywały wejście do Cezareum na długo po tym, jak całe mauzoleum uległo zniszczeniu. Później oba obeliski wywieziono za granicę (jeden stoi dziś w nowojorskim Central Parku, a drugi nad Tamizą w Londynie). @PJak dokładnie wyglądało Cezareum, nie wiadomo. Nasza wiedza opiera się na krótkich opisach starożytnych autorów. Architektura świątyni, jak i innych wielkich budowli w Aleksandrii, była utrzymana w stylu greckim. Ma pewno znajdowało się tam centralne sanktuarium otoczone dziedzińcami i stoami (rzędami kolumn), które przypuszczalnie tworzyły zewnętrzne 'mury'. W salach i portykach między stoami przechowywano zwoje, można tam było także spotykać się lub oddawać cichej lekturze."
        }
    }
    message_plague_of_locusts {
        id: 483,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title {
            text: "Plaga szarańczy",
        }
        content {
            text: "Z całego Egiptu napływają wieści o rojach żarłocznej szarańczy pustoszącej pola.  Strzeż się ich nadejścia przed następnymi żniwami!"
        }
    }
    message_plague_of_frogs {
        id: 484,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title {
            text: "Plaga żab",
        }
        content {
            text: "Przekleństwo spadło na naszą ziemię! Tysiące żab opanowały ulice i domy."
        }
    }
    message_hailstorm {
        id: 485,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title {
            text: "Grad",
        }
        content {
            text: "Wichura niesie ze sobą śmierć i zniszczenie! Okrutny grad nie zna litości.  Niech bogowie zlitują się nad każdym, kto nie zdążył w porę schronić się przed tym morderczym deszczem lodu."
        }
    }
    message_river_of_blood {
        id: 486,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title {
            text: "Rzeka krwi",
        }
        content {
            text: "Biada nam!  Wody, które niegdyś były źródłem życia i pożywienia, są zatrute krwią.  Ile czasu upłynie, nim skończy się ta klątwa?"
        }
    }
    message_history_pharos_lighthouse {
        id: 487,
        
        size [30, 20]
        image {
            id: 1006,
            pos [15, 15]
        }
        title {
            text: "Latarnia morska z Faros",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "@PChoć dzięki rozbudowanej linii brzegowej i dużej naturalnej przystani Aleksandria miała doskonałą lokalizację na port handlowy, jej poważnym mankamentem były groźne mielizny.  Z tego względu postanowiono wybudować na wyspie Faros, w pobliżu wejścia do portu, wysoką laatrnię morską, która nie tylko wskazywałaby drogę żeglarzom, ale i stałaby się nową atrakcją w mieście, jeszcze bardziej rozsławiającą jego imię.  @PLatarnię na Faros zbudowano głównie z białego marmuru, sprowadzonego w większości z Wysp Książęcych nieopodal dzisiejszej Turcji.  Na wieżę składały się trzy kondygnacje: czworokątna podstawa, ośmiokątne piętro i walcowaty szczyt.  Po spiralnych schodach na górę można było nawet prowadzić objuczone zwierzęta, przy pomocy których dostarczano drewno na płonące tam olbrzymie ognisko.  Całość wieńczył (według niektórych relacji) posąg Posejdona; zdaniem innego autora był to Zeus bądź obaj bogowie naraz. @PBudowę latarni na Faros rozpoczął pierwszy Ptolemeusz (Auletes), ale ukończono ją dopiero w roku 283 p.n.e. za panowania jego syna, Ptolemeusz Filadelfusa.  Wszystkie relacje zgodnie piszą, że wyglądała imponująco i na pewno zasługiwała na miano jednego z siedmiu cudów starożytnego świata. @PLatarnię zniszczyli nie ludzie, lecz seria trzęsień ziemi, jakie nawiedziły ten region.  Najwyższa kondygnacja runęła w 303 roku n.e., a reszta dotrwała do 8 sierpnia 1303 roku, kiedy to potężny wstrząs (odczuwalny w całej wschodniej części basenu Morza Śródziemnego) zwalił niemal całą konstrukcję do morza.  Dziś w miejscu wspaniałej latarnii na wyspie Faros stoi fort wzniesiony przez mameluckiego sułtana Kajtbeja."
        }
    }
    message_building_alexandria_library {
        id: 488,
        
        size [30, 28]
        title {
            text: "Biblioteka Aleksandryjska",
        }
        content {
            text: "Uczeni i inni mędrcy z całego znanego świata ściągają do Biblioteki Aleksandryjskiej, największego skarbca wiedzy ludzkości. @PAby wybudować Bibliotekę Aleksandryjską, musisz najpierw wybrać odpowiedni teren. O tym, że dane miejsce nadaje się pod budowę, świadczy jednolicie zielony zarys budowli. Do budowy rusztowań potrzeba @363cieśli i @94drewna, a do cięcia i układania marmuru - @363kamieniarzy. Marmur trzeba będzie sprowadzać @47szlakiem&handlowym. Na ostatnim etapie budowy konieczne będzie nieco miedzi. @PAby wznieść Bibliotekę Aleksandryjską, trzeba skorzystać z @8obozów pracy, z @363gildii&kamieniarzy i @363gildii&cieśli. Cieślom niezbędne będzie @94drewno do budowy rusztowań; jeśli jest ono niedostępne w mieście, można je importować. Od partnera handlowego trzeba też @47sprowadzić biały marmur. Aby wykończyć budowlę, niezbędna jest pewna ilość @93miedzi, pochodzącej albo z kopalń należących do miasta, albo od partnera handlowego. @PAby zapytać @369kierownika&budowy o to, jak postępują prace budowlane, kliknij Bibliotekę Aleksandryjską prawym przyciskiem myszy. @L@PKliknij @481tutaj, aby dowiedzieć się czegoś więcej o historii Biblioteki Aleksandryjskiej."
        }
    }
    message_building_pharos_lighthouse {
        id: 489,
        
        size [30, 28]
        title {
            text: "Latarnia morska z Faros",
        }
        content {
            text: "Imponująca latarnia morska na wyspie Faros w dzień i w nocy wskazuje drogę marynarzom pokonującym zdradzieckie mielizny koło wejścia do aleksandryjskiego portu. @PLatarnię morską można wybudować tylko na skalistym gruncie na wyspie Faros w porcie. Wybierz z menu Budowle religijne: Lista monumentów pozycję 'Latarnia Faros', a następnie przesuń kursorem nad skałami na wyspie w pobliżu zewnętrznego wejścia do portu.  Zielony kolor całego zarysu budowli oznacza, że można ją postawić w danym miejscu. @PPo przygotowaniu terenu trzeba zapewnić robotnikom marmur.  Sprowadza się go z innego miasta @47szlakiem&handlowym.  Cięciem i układaniem marmuru zajmą się @363kamieniarze. Po rozpoczęciu budowy potrzebni będą też @363cieśle oraz @94drewno na rusztowania. @PAby zapytać @369kierownika&budowy o to, jak postępują prace budowlane, kliknij latarnię prawym przyciskiem myszy. @LKliknij @487tutaj, aby dowiedzieć się czegoś więcej o latarni morskiej na wyspie Faros."
        }
    }
    message_building_caesareum {
        id: 490,
        
        size [30, 28]
        title {
            text: "Cezareum",
        }
        content {
            text: "Jednym z największych arcydzieł architektonicznych Aleksandrii było bez wątpienia Cezareum, rozległy kompleks świątynny nad samym morzem, widoczny z daleka dla żeglarzy wpływających do tutejszego portu. @PAby przystąpić do budowy Cezareum, w Panelu sterowania wybierz odpowiednią pozycję z menu Struktury religijne: Monumenty. Pojawi się zarys budowli, którym trzeba poszukać wystarczająco dużego obszaru nadającego się pod budowę.  O tym, że dane miejsce jest odpowiednie, świadczy zielony kolor całego zarysu. @PPo wybraniu odpowiedniego miejsca można rozpocząć właściwe prace budowlane. Chłopi z @8obozu&pracy najpierw przygotują teren, odsłaniając leżącą poniżej skałę.  Potem pojawią się @363kamieniarze z gildii kamieniarzy, by wznieść budowlę z białego marmuru dostarczanego przez chłopów z @4magazynu. Biały marmur trzeba @47sprowadzić od partnera handlowego. Chłopi zaczną przeciągać budulec na plac budowy w momencie, kiedy w jednym magazynie znajdą się cztery bloki. @PPodczas budowy niezbędni też będą @363cieśle z gildii cieśli, którzy z @94drewna postawią rusztowania. Jeśli miasto nie posiada własnego drewna, trzeba je będzie sprowadzić. Pod koniec budowy konieczne będzie również dostarczenie z magazynu pewnej ilości granitu, który można sprowadzić, jeśli miasto nie posiada własnego @95kamieniołomu."
        }
    }
    message_crime_wave {
        id: 491,
        type: 2,
        
        size [30, 20]
        urgent: 1,
        title {
            text: "Fala przestępstw",
        }
        content {
            text: "Oby bogowie zlitowali się nad nami! Po naszym mieście grasuje banda bezwzględnych przestępców żądnych cudzego bogactwa.  Zatrzymaj ich, nim ograbią nas z wszystkich skarbów."
        }
    }
    message_building_abu_simbel {
        id: 492,
        
        size [30, 28]
        title {
            text: "Abu Simbel",
        }
        content {
            text: "@PŚwiątynia w Abu Simbel to monumentalna budowla wyciosana na rozkaz Ramzesa II w piaskowcach wznoszących się w Nubii nad górnym Nilem. @PAby przystąpić do budowy Abu Simbel, wybierz odpowiednią pozycję z menu Struktury religijne: Monumenty. Pojawi się zarys budowli. Abu Simbel musi być w większości wykute w skalnym urwisku, natomiast wystające z jednej strony wejście musi się znaleźć na odsłoniętym terenie.  Zarysem trzeba przesuwać tak długo, aż cały stanie się zielony. Wybór lokalizacji należy potwierdzić kliknięciem myszki. @PW znalezieniu odpowiedniej lokalizacji może pomóc ‘wyprostowanie’ na chwilę urwisk. Wystarczy w tym celu wcisnąć klawisz 'H' lub wybrać z listy @18widoków opcję ‘Ukryj urwiska’. Aby skały pojawiły się ponownie, trzeba jeszcze raz wcisnąć 'H' lub wybrać z listy pozycję 'Zwykły'.  @PPo wybraniu odpowiedniego miejsca trzeba znaleźć robotników, a zwłaszcza @363kamieniarzy, którzy wykują komory w litej skale oraz @363cieśli, którzy wzniosą rusztowania. Cieślom będzie potrzebne do tego drewno, które można sprowadzić @47szlakiem&handlowym, bądź też pozyskać przy pomocy @94drwala. @PAby zapytać @369kierownika&budowy o to, jak postępują prace budowlane, kliknij Abu Simbel prawym przyciskiem myszy. @LKliknij @493tutaj, aby dowiedzieć się czegoś więcej o najsławniejszej budowli Ramzesa II."
        }
    }
    message_history_abu_simbel {
        id: 493,
        
        size [30, 20]
        image {
            id: 1007,
            pos [15, 15]
        }
        title {
            text: "Abu Simbel",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "@PRamzes Wielki (Ramzes II) władał Egiptem około 1279-1212 p.n.e.  W swym długim życiu wzniósł wiele świątyń i monumentalnych budowli, z których najwspanialsza powstała w Abu Simbel.   @PNiecałe 600 km na południe od Teb, w prowincji Nubii, kamieniarze Ramzesa wykuli w różowym piaskowcu schodzącym stromo ku dolinie Nilu cztery olbrzymie siedzące posągi faraona.  Każdy ma ponad 20 m wysokości i ustępuje wielkością tylko Sfinksowi w Gizie.  Pomiędzy nimi znajduje się wylot tunelu prowadzącego do podziemnej świątyni wykutej ok. 50 m w głąb skalnej ściany. Całość zwrócona jest na wschód i zaprojektowana w ten sposób, że dwa razy w roku światło wschodzącego słońca wpada do wnętrza, oświetlając pod tylną ścianą trzy mniejsze posągi Ramzesa, Ammona i Ra.  W świątyni znajduje się także posąg boga Ptah, schowany przed promieniami słońca, ponieważ jest on kojarzony ze światem podziemi.   @PAbu Simbel ukończono około roku 1256 p.n.e.  W ciągu tysięcy lat budowlę zasypał piasek. Odkrył ją dopiero w 1817 roku archeolog Giovanni Belzoni.  Kiedy w połowie lat 60. XX wieku świątyni groziło zalanie przez wodę w związku z budowaną właśnie tamą asuańską, Abu Simbel wycięto ze skał i starannie zrekonstruowano w wyżej położonym miejscu - wyczyn ten bez wątpienia zrobiłby duże wrażenie na starożytnych Egipcjanach."
        }
    }
    message_tutorial_major_plagues {
        id: 494
        
        size [30, 28]
        title { text: "Plagi" }
        content { text: "Na miasto mogą spaść rozmaite nieszczęścia, bez względu na jego wielkość i zamożność, a do najgorszych należą plagi.  Jeśli znajduje się ono w niezbyt zdrowej okolicy, może wybuchnąć epidemia, która doprowadzi do spadku liczby mieszkańców wskutek zgonów i emigracji.  Inne plagi związane są albo z jakąś określoną misją, albo z klątwą rzuconą przez rozgniewanego boga.  Najważniejsze z nich to rzeka krwi, żaby, grad oraz szarańcza. Efektem każdej z tych plag jest oczywiście natychmiastowy spadek @39sentymentu&do&miasta i inne negatywne następstwa. @L@LEpidemia @LKiedy w mieście panują kiepskie warunki zdrowotne, w jednym z zagrożonych domostw może dojść do wybuchu epidemii, która szybko rozprzestrzeni się po okolicy.  Domy, których mieszkańcy zachorują, wymagają przed ponownym zasiedleniem dwumiesięcznej kwarantanny.  Więcej na temat epidemii oraz tego, jak jej uniknąć, można znaleźć w części @53zdrowie&w&mieście. @L@LRzeka krwi @LRzeka krwi może się pojawić jako wydarzenie związane z jakąś określoną misją bądź jako klątwa rzucona przez boginię Bastet, opiekunkę ogniska domowego, jeśli mieszkańcy nie będą zabiegać o jej względy.  Rzeki i zbiorniki w mieście na kilka miesięcy zmieniają kolor na czerwony i nie można z nich czerpać @44wody&pitnej.  Wskutej tej plagi nie będą także działać @84nabrzeża&rybackie, dźwigi wodne, @94zbieracze&trzciny, @62studnie oraz @61dostawy&wody.  Z powodu zatrucia nagle spadną zapasy wody w domach, zwłaszcza tych położonych najbliżej rzeki.  Zwiększy się też ryzyko pojawienia się chorób i malarii, również najbardziej w domach nad samą rzeką (więcej na temat chorób i malarii można znaleźć w części @53zdrowie&w&mieście).   @L@LŻaby @LPlaga żab może się pojawić jako wydarzenie związane z jakąś określoną misją bądź jako klątwa rzucona na miasto przez boga Ptah, patrona rzemieślników, jeśli uzna, że mieszkańcy go lekceważą.  Od strony wody nadciągną wówczas tysiące żab, które na wiele miesięcy wypędzą mieszkańców z ich domów.  Przed plagą tą można się bronić, wznosząc mury i budowle w taki sposób, by uniemożliwić żabom dotarcie do bogatszych rezydencji. @L@LGrad @LGrad może się pojawić jako wydarzenie związane z jakąś określoną misją bądź jako klątwa rzucona przez boga zła, Seta, jeśli mieszkańcy nie będą składać mu hołdów.  Spadając na miasto, grad może zabijać mieszkańców, żołnierzy (w tym również wrogie wojska) i zwierzęta, a sztorm może zatapiać statki. @L@LSzarańcza @LPlaga szarańczy może się pojawić jako wydarzenie związane z jakąś określoną misją bądź jako klątwa rzucona przez Ozyrysa, boga upraw, jeśli rozgniewa go brak należytego szacunku.  Plaga ta zagraża przede wszystkim @45uprawom.  Rój szarańczy spadnie na pola, zarówno na terasach zalewowych, jak i łąkach, i pożre niezebrane jeszcze plony.   @L@LAby dowiedzieć się więcej o największych plagach, jakie nawiedzały ziemię faraonów, kliknij @495tutaj." }
    }
    message_history_major_plagues {
        id: 495,
        
        size [30, 20]
        image {
            id: 1010,
            pos [15, 15]
        }
        title {
            text: "Największe plagi",
            pos [125, 15]
        }
        subtitle {
            text: "Historia",
        }
        content {
            text: "W XIII wieku p.n.e., za panowania Setiego I i jego syna Ramzesa Wielkiego (Ramzesa II), żyjący w Egipcie Hebrajczycy zostali zmuszeni do niewolniczej pracy przy wznoszeniu monumentalnych budowli.  Jak podaje biblijna Księga Wyjścia, jednemu z nich, Mojżeszowi, ukazał się Bóg Jahwe, który obiecał pomóc im w ucieczce.  Mając takie poparcie, Mojżesz dziesięć razy zwracał się do faraona, by ten pozwolił wyjść z Egiptu jego ludowi, ale Ramzes pozostał głuchy na te prośby. Każda odmowa ściągała na Egipcjan inna plagę, która nie dotykała przy tym więzionych Hebrajczyków.  Najpierw woda w rzece zamieniła się w krew, przez co zginęły w niej ryby i nie można jej było pić.  Potem ze stawów i rzek wyszły żaby, wypędzając mieszkańców z domów. Siódmą plagą był straszliwy grad, który zabijał ludzi i zwierzęta, niszcząc zarazem uprawy jęczmienia i lnu.  Po ósmej odmowie nadciągnęła szarańcza, która przesłoniła niebo i pożarła wszystkie rośliny, jakie ocalały z poprzedniej plagi. Ramzes ugiął się dopiero po dziesiątej pladze, gdy hebrajski Bóg zabił wszystkie pieworodne dzieci Egipcjan i ich zwierząt, choć i wówczas kazał swym wojskom ścigać uciekinierów przez Morze Czerwone. @PPlag tych nie wspomina żaden ze znanych nam ówczesnych dokumentów egipskich, ale zachowały się relacje o podobnych katastrofach wcześniej i później.  Nawet współczesnych ludzi nęka niekiedy grad i szarańcza."
        }
    }
    message_mummy_attacks {
        id: 496,
        type: 2,
        
        size [30, 20]
        urgent: 1
        title { text: "Mumia atakuje!" }
        content { text: "Mumia ożyła i chodzi po ulicach naszego miasta.  Zatrzymaj ją, nim ta klątwa dotknie całą naszą ziemię." }
    }
    message_wrath_of_bast_lions {
        id: 497,
        type: 2,

        size [30, 20]
        title { text: "Gniew Bastet" }
        video { text: "@20" }
        content { text: "Cierpliwość Bastet się wyczerpała. Ze swoich świątyń – a nawet z zoo, jeśli je masz – wypuszcza na ulice stado lwów. Mieszkańcy i żołnierze rozpierzchają się, gdy zaczyna się polowanie – oddaj cześć Bogini Domu, zanim więcej krwi splami drogi." }
    }
    message_invasion_quick_battle {
        id: 498,
        type: 7,
        size [30, 16]
        title { text: "Wróg u bram" }
        content { text: "Siły najeźdźcy dotarły do bram miasta i czekają na bitwę. Za kilka dni twoi generałowie rozstrzygną walkę według siły wojsk – możesz też rozkazać im uderzyć teraz. Ręczne dowodzenie kompaniami jest wstrzymane na czas tej fali. @PKliknij „Idź do problemu”, aby ponownie otworzyć panel szybkiej bitwy." }
    }
    message_invasion_auto_resolve_win {
        id: 499,
        type: 2,
        size [30, 16]
        title { text: "Zwycięstwo!" }
        content { text: "Twoi generałowie rozstrzygnęli bitwę. Najeźdźcy zostali pokonani. Część twoich żołnierzy poległa w walce." }
    }
    message_invasion_auto_resolve_lose {
        id: 500,
        type: 2,
        size [30, 16]
        title { text: "Klęska" }
        content { text: "Generałowie donoszą o klęsce. Siły najeźdźcy były zbyt potężne. Wielu twoich żołnierzy poległo – ale wróg wycofuje się z pola bitwy." }
    }
    message_invasion_bribe_withdraw {
        id: 531,
        type: 2,
        size [30, 16]
        title { text: "Danina przyjęta" }
        content { text: "Najeźdźcy przyjęli twoją daninę i się wycofali. Skarbiec zubożał – ale miasto ocalało." }
    }
    message_wrath_of_seth_asps {
        id: 501,
        type: 2,

        size [30, 20]
        title { text: "Gniew Setha" }
        video { text: "@21" }
        content { text: "Rozwścieczony Seth nie znajduje żadnej kompanii, którą mógłby przekląć – zsyła więc żmije ze swoich świątyń na twoje ulice. Mieszkańcy uciekają przed polującymi wężami. Przebłagaj Boga Zniszczenia, zanim poleje się więcej krwi." }
    }
    message_wrath_of_ptah_scorpions {
        id: 509,
        type: 2,

        size [30, 20]
        title { text: "Gniew Ptaha" }
        video { text: "@22" }
        content { text: "Ptah nie znajduje warsztatów do zburzenia – zsyła więc skorpiony ze swoich świątyń na twoje ulice. Mieszkańcy rozpierzchają się, gdy dosięga ich żądło gniewu rzemieślnika. Oddaj cześć Bogu Rzemiosł, zanim więcej krwi splami drogi." }
    }

    // Random / .map table events (price_change / demand_change / random_event).
    // Titles align with localization group 19 banner strings used by OG Popup Messages.
    message_kingdome_raises_wages {
        id: 502,
        type: 2,
        size [30, 20]
        title { text: "Wzrost płac w królestwie" }
        content { text: "Płace w całym Królestwie wzrosły. Twoi robotnicy mogą odejść w poszukiwaniu lepszego życia, jeśli nie będą zarabiać tyle, co ich koledzy w innych miastach." }
    }
    message_kingdome_lowers_wages {
        id: 503,
        type: 2,
        size [30, 20]
        title { text: "Spadek płac w królestwie" }
        content { text: "Płace w całym Królestwie Egiptu spadły. Wygląda na to, że wszędzie ludzie są gotowi pracować za mniej." }
    }
    message_price_increased {
        id: 504,
        type: 2,
        size [30, 20]
        title { text: "Wzrost cen" }
        content { text: "Cena jednego z towarów handlowych wzrosła." }
    }
    message_price_decreased {
        id: 505,
        type: 2,
        size [30, 20]
        title { text: "Spadek cen" }
        content { text: "Cena jednego z towarów handlowych spadła." }
    }
    message_increased_trading {
        id: 506,
        type: 2,
        size [30, 20]
        title { text: "Większy handel z miastem" }
        content { text: "Jedno z miast handlowych będzie w tym roku kupować lub sprzedawać więcej pewnego towaru." }
    }
    message_decreased_trading {
        id: 507,
        type: 2,
        size [30, 20]
        title { text: "Mniejszy handel z miastem" }
        content { text: "Jedno z miast handlowych będzie w tym roku kupować lub sprzedawać mniej pewnego towaru." }
    }
    message_trade_stopped {
        id: 508,
        type: 2,
        size [30, 20]
        title { text: "Handel wstrzymany" }
        content { text: "Jedno z miast handlowych nie będzie w tym roku handlować pewnym towarem." }
    }

    // Monument completion popups (keys match city_message_post from mastaba/pyramid).
    // Eventmsg PHRASE_* strings are for the event system; these are lang message ids.
    pyramid_congratulations {
        id: 520,
        size [30, 18]
        title { text: "Piramida ukończona!" }
        content {
            text: "To wspaniałe osiągnięcie! Po niezliczonych miesiącach pracy piramida jest wreszcie gotowa!"
        }
    }
    stepped_pyramid_congratulations {
        id: 521,
        size [30, 18]
        title { text: "Schodkowa piramida ukończona!" }
        content {
            text: "Nareszcie schodkowa piramida jest ukończona! Ten monument po wsze czasy będzie świadczył o twoich zdolnościach."
        }
    }
    bent_pyramid_congratulations {
        id: 522,
        size [30, 18]
        title { text: "Pochylona piramida ukończona!" }
        content {
            text: "Budowa pochylonej piramidy wreszcie dobiegła końca! To zdumiewające osiągnięcie twojego miasta."
        }
    }
    sun_temple_congratulations {
        id: 523,
        size [30, 18]
        title { text: "Świątynia Słońca ukończona!" }
        content {
            text: "Po wielu miesiącach trudu prace przy Świątyni Słońca wreszcie się zakończyły. To wielkie osiągnięcie twojego miasta!"
        }
    }
    abu_simbel_congratulations {
        id: 525,
        size [30, 18]
        title { text: "Abu Simbel ukończone!" }
        content {
            text: "To naprawdę wspaniałe osiągnięcie! Twoi wykwalifikowani robotnicy stworzyli wieczny monument, który głosi chwałę naszego faraona i potęgę Egiptu."
        }
    }
    caesareum_congratulations {
        id: 526,
        size [30, 18]
        title { text: "Cezareum ukończone!" }
        content {
            text: "Święty przybytek i olśniewające ogrodowe dziedzińce Cezareum są nareszcie ukończone! Wieść o jego wspaniałym pięknie już rozchodzi się po całej krainie."
        }
    }
    alex_library_congratulations {
        id: 527,
        size [30, 18]
        title { text: "Biblioteka Aleksandryjska ukończona!" }
        content {
            text: "Po wielu trudach piękne, ręcznie rzeźbione drzwi wspaniałej Wielkiej Biblioteki w Aleksandrii można szeroko otworzyć dla uczonych całego świata."
        }
    }
    lighthouse_congratulations {
        id: 529,
        size [30, 18]
        title { text: "Latarnia na Faros ukończona!" }
        content {
            text: "Po morzu potu i niemałej przelanej krwi robotnicy ostrożnie ułożyli ostatni blok marmuru cudownej latarni na Faros! Jasne światło z jej strzelistej wieży już przyciąga kupców z daleka i bliska."
        }
    }
    mausoleum_congratulations {
        id: 530,
        size [30, 18]
        title { text: "Mauzoleum ukończone!" }
        content {
            text: "Święte mauzoleum jest wreszcie gotowe! To niezwykłe osiągnięcie twojego miasta."
        }
    }
    mudbrick_pyramid_congratulations {
        id: 528,
        size [30, 18]
        title { text: "Ceglana piramida ukończona!" }
        content {
            text: "Kamieniarze dokończyli ostatnie prace przy lśniącej okładzinie z przedniego wapienia i ceglana piramida jest wreszcie gotowa!"
        }
    }
    sphinx_congratulations {
        id: 532,
        size [30, 18]
        title { text: "Sfinks ukończony!" }
        content {
            text: "Nareszcie kamieniarze skończyli rzeźbić potężnego Sfinksa.  Ten monument będzie czuwał nad Egiptem przez wszystkie wieki."
        }
    }
    message_dike_breach {
        id: 524,
        type: 2,
        size [30, 16]
        title { text: "Przerwana grobla" }
        content { text: "Gniew Ozyrysa wyrwał luki w groblach na równinie zalewowej. Zamknięte niecki zostały rozszczelnione – napraw groble przed następnym wylewem, jeśli chcesz zatrzymać jego dar." }
    }
}
