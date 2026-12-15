log_info("akhenaten: gods started")

gods = [
    {
        type: GOD_OSIRIS,
        shrine_type: BUILDING_SHRINE_OSIRIS,
        temple_type: BUILDING_TEMPLE_OSIRIS,
        complex_type: BUILDING_TEMPLE_COMPLEX_OSIRIS,
    }

    {
        type: GOD_RA,
        shrine_type: BUILDING_SHRINE_RA,
        temple_type: BUILDING_TEMPLE_RA,
        complex_type: BUILDING_TEMPLE_COMPLEX_RA,
    }

    {
        type: GOD_PTAH,
        shrine_type: BUILDING_SHRINE_PTAH,
        temple_type: BUILDING_TEMPLE_PTAH,
        complex_type: BUILDING_TEMPLE_COMPLEX_PTAH,
    }

    {
        type: GOD_SETH,
        shrine_type: BUILDING_SHRINE_SETH,
        temple_type: BUILDING_TEMPLE_SETH,
        complex_type: BUILDING_TEMPLE_COMPLEX_SETH,
    }

    {
        type: GOD_BAST,
        shrine_type: BUILDING_SHRINE_BAST,
        temple_type: BUILDING_TEMPLE_BAST,
        complex_type: BUILDING_TEMPLE_COMPLEX_BAST,
    }
]

god_mood_bolts = [
    { min_mood: 90, happy_ankhs: [6, 4, 2, 1, 1], wrath_bolts: [0, 0, 0, 0, 0] }
    { min_mood: 80, happy_ankhs: [3, 2, 1, 1, 0], wrath_bolts: [0, 0, 0, 0, 0] }
    { min_mood: 70, happy_ankhs: [2, 1, 0, 0, 0], wrath_bolts: [0, 0, 0, 0, 0] }
    { min_mood: 31, happy_ankhs: [0, 0, 0, 0, 0], wrath_bolts: [0, 0, 0, 0, 0] }
    { min_mood: 21, happy_ankhs: [0, 0, 0, 0, 0], wrath_bolts: [0, 0, 0, 1, 2] }
    { min_mood: 11, happy_ankhs: [0, 0, 0, 0, 0], wrath_bolts: [0, 1, 1, 2, 3] }
    { min_mood:  0, happy_ankhs: [0, 0, 0, 0, 0], wrath_bolts: [1, 1, 2, 4, 5] }
]
