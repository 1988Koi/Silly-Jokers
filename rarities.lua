SMODS.Rarity {
    key = "godly",
    pools = {
        ["Joker"] = true
    },
    default_weight = 0,
    badge_colour = HEX('ff0000'),
    loc_txt = {
        name = "Godly"
    },
    get_weight = function(self, weight, object_type)
        return weight
    end,
}