module campaigns

require engine_natives

[script_call]
function load_campaigns() {
    add_campaign(Campaign.pharaoh_predynastic, [0, 1, 2], "Predynastic: Nubt, Thinis, Perwadjyt")
    add_campaign(Campaign.pharaoh_archaic, [3, 4, 5, 6, 7], "Archaic: Nekhen, Men-nefer, Timna, then Behdet or Abedju")
    add_campaign(Campaign.pharaoh_old_kingdom, [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22],
        "Old Kingdom: Selima Oasis, Abu, Saqqara, Serabit Khadim, Meidum, Buhen, South Dashur, North Dashur, Iunet, On, Rostja, Bahariya Oasis, Djedu, Dakhla Oasis, Dunqul Oasis")
    add_campaign(Campaign.pharaoh_middle_kingdom, [23, 24, 25, 26, 27, 28, 29, 30, 31],
        "Middle Kingdom: Thinis, Waset, Kebet, Menat Khufu, Itjtawy, Iken, Sawu, Heh, Bubastis")
    add_campaign(Campaign.pharaoh_new_kingdom, [32, 33, 34, 35, 36, 37],
        "New Kingdom: Khmun, Sauty, Byblos, Baki, Rowarty, Hetepsenusret")
    add_campaign(Campaign.cleopatra_valley_of_the_kings, [38, 39, 40],
        "Valley of the Kings: Thutmose, Tutankhamun, Seti")
    add_campaign(Campaign.cleopatra_ramses_ii, [41, 42, 43, 44],
        "Ramses II: Sumur, Qadesh, Abu Simbel, Ramses in the Valley")
    add_campaign(Campaign.cleopatra_ancient_conquerors, [45, 46, 47], "Ancient Conquerors: Pi-Yer, Migdol, Tanis")
    add_campaign(Campaign.cleopatra_cleopatras_capital, [48, 49, 50, 51, 52],
        "Cleopatra's Capital: Alexandria, Alexandria, Maritis, Alexandria, Actium")
}

[script_call]
function load_custom_maps() {
    add_custom_map(127, "data/default.map")
    add_custom_map(128, "Alexandria.map")
    add_custom_map(129, "Bridges.map")
    add_custom_map(130, "Sandbox.map")
    add_custom_map(131, "Cataract.map")
    add_custom_map(132, "Chariot Blitz.map")
    add_custom_map(133, "Empire.map")
    add_custom_map(134, "Default.map")
    add_custom_map(135, "Enkomi.map")
}
