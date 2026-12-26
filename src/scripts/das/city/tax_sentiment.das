module tax_sentiment

[config_table]
function tax_sentiment_model(var model : tax_sentiment_model_t) {
    with (model) {
        hint = "OG Tax_Sentiment_Model_Normal.txt; columns by the share of taxed people: 0%, 1-9%, 10-19%, 20-29%, 30-39%, 40-49%, 50-59%, 60-69%, 70-79%, 80-89%, 90-100%"
        difficulty_shift.add(difficulty = Difficulty.very_easy, shift = 3,
            hint = "Tax_Sentiment_Model_VeryEasy.txt is Normal + 3")
        difficulty_shift.add(difficulty = Difficulty.easy, shift = 1,
            hint = "Tax_Sentiment_Model_Easy.txt is Normal + 1")
        difficulty_shift.add(difficulty = Difficulty.normal, shift = 0,
            hint = "Tax_Sentiment_Model_Normal.txt")
        difficulty_shift.add(difficulty = Difficulty.hard, shift = -1,
            hint = "Tax_Sentiment_Model_Hard.txt is Normal - 1")
        difficulty_shift.add(difficulty = Difficulty.very_hard, shift = -2,
            hint = "Tax_Sentiment_Model_Impossible.txt is Normal - 2")
        rows.add(tax_rate = 0, by_taxed_share = [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3])
        rows.add(tax_rate = 1, by_taxed_share = [3, 3, 3, 2, 2, 2, 2, 2, 2, 3, 2])
        rows.add(tax_rate = 2, by_taxed_share = [3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2])
        rows.add(tax_rate = 3, by_taxed_share = [3, 3, 2, 1, 1, 1, 1, 1, 2, 2, 1])
        rows.add(tax_rate = 4, by_taxed_share = [3, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1])
        rows.add(tax_rate = 5, by_taxed_share = [3, 2, 1, 1, 0, 0, 0, 1, 1, 1, 1])
        rows.add(tax_rate = 6, by_taxed_share = [3, 2, 1, 0, 0, 0, 0, 0, 0, 1, 0])
        rows.add(tax_rate = 7, by_taxed_share = [3, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0])
        rows.add(tax_rate = 8, by_taxed_share = [3, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0])
        rows.add(tax_rate = 9, by_taxed_share = [3, 1, 1, 0, 0, -1, -1, 0, 0, 0, 0])
        rows.add(tax_rate = 10, by_taxed_share = [3, 1, 0, 0, 0, -1, -1, -1, 0, -1, -1])
        rows.add(tax_rate = 11, by_taxed_share = [3, 1, 0, 0, -1, -2, -2, -1, -1, -1, -1])
        rows.add(tax_rate = 12, by_taxed_share = [3, 1, 0, -1, -1, -2, -2, -2, -1, -1, -2])
        rows.add(tax_rate = 13, by_taxed_share = [3, 1, 0, -1, -2, -3, -3, -2, -2, -2, -2])
        rows.add(tax_rate = 14, by_taxed_share = [3, 1, 0, -1, -2, -3, -3, -3, -2, -2, -3])
        rows.add(tax_rate = 15, by_taxed_share = [3, 1, 0, -2, -3, -4, -4, -3, -3, -3, -3])
        rows.add(tax_rate = 16, by_taxed_share = [3, 1, -1, -2, -3, -5, -4, -4, -4, -4, -4])
        rows.add(tax_rate = 17, by_taxed_share = [3, 1, -1, -2, -4, -5, -5, -4, -4, -4, -4])
        rows.add(tax_rate = 18, by_taxed_share = [3, 1, -1, -3, -4, -5, -5, -5, -4, -4, -5])
        rows.add(tax_rate = 19, by_taxed_share = [3, 1, -1, -3, -5, -6, -6, -5, -5, -5, -5])
        rows.add(tax_rate = 20, by_taxed_share = [3, 1, -1, -3, -5, -6, -6, -6, -5, -5, -5])
        rows.add(tax_rate = 21, by_taxed_share = [3, 1, -1, -3, -5, -6, -6, -6, -6, -5, -6])
        rows.add(tax_rate = 22, by_taxed_share = [3, 1, -1, -4, -6, -7, -7, -6, -6, -6, -6])
        rows.add(tax_rate = 23, by_taxed_share = [3, 1, -2, -4, -6, -7, -7, -7, -6, -6, -6])
        rows.add(tax_rate = 24, by_taxed_share = [3, 1, -2, -4, -7, -8, -7, -7, -6, -6, -6])
        rows.add(tax_rate = 25, by_taxed_share = [3, 1, -2, -5, -8, -9, -8, -7, -7, -7, -7])
    }
}
