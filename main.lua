SMODS.current_mod.optional_features = {
    custom_rarities = true
}

local function load_rarities_file()
    local mod_path = SMODS.current_mod.path
    assert(SMODS.load_file("rarities.lua"))()
end

load_rarities_file()

SMODS.Atlas{
    key = 'edibles',
    path = 'N_Tarots.png',
    px = 71,
    py = 95
}

SMODS.Atlas{
    key = 'Jokers',
    path = 'Modded.png',
    px = 71,
    py = 95
}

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

SMODS.ConsumableType {
    key = 'never_spectral',
    default = 'never_soul',
    collection_rows = {5},
    primary_colour = G.C.SET.Spectral,
    secondary_colour = G.C.SECONDARY_SET.Spectral,
    loc_txt = {
        name = 'Never',
        collection = 'Never Cards'
    },
    shop_rate = 0,
    default = "c_neversoul"
}

SMODS.Consumable {
    key = 'never_soul',
    set = 'never_spectral',
    atlas = "edibles",
    pos = { x = 6, y = 5},
    soul_pos = {x = 9, y = 5},
    loc_txt = {
        name = "Never Soul",
        Text = 
        "Something truly powerful",
        "Is hiding here."
    },
    hidden = false,
    use = function (self, card, area, copier)
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function ()
                play_sound('timpani')
                SMODS.add_card({ set = 'Joker', rarity = 'silly_godly'})
                card:juice_up(0.3, 0.5)
                return true
            end
        }))
        delay(0.6)
    end,
    can_use = function (self, card)
        return G.jokers and #G.jokers.cards < G.jokers.config.card_limit
    end,
    draw = function (self, card, layer)
        if (layer == 'card' or layer == 'both') and card.sprite_facing == 'front' then
            card.children.center:draw_shader('booster', nil, card.ARGS.send_to_shader)
    end
        
    end
}

SMODS.Sound {
    key = "fishh",
    path = "fishh.ogg",
    pitch = 1.0,
    volume = 0.5
}

SMODS.Joker{
    key = 'Minos',
    loc_txt = {
        name = 'Minos',
        text = {
            'Every scored card',
            'gets gold, polychrome and red seal'
        }
    },
    cost = 5,
    unlocked = true,
    rarity = "silly_godly",
    atlas = 'Jokers',
    pools = { ["Joker"] = true},
    pos = {x = 8, y = 0},
    config = { extra = {} },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.m_gold
        return {}
    end,
    calculate = function (self, card, context)
    if context.before and not context.blueprint then
        for _, scored_card in ipairs(context.scoring_hand) do
            scored_card:set_ability('m_gold', nil, true)
            scored_card:set_seal('Red')
            scored_card:set_edition('e_polychrome')

            G.E_MANAGER:add_event(Event({
                func = function ()
                    scored_card:juice_up()
                    return true
                end
            }))
        end
    end
end
}

SMODS.Joker{
    key = 'Sisyphus',
    loc_txt = {
        name = 'Sisyphus',
        text = {
            'Every scored card',
            'gets glass and red seal'
        }
    },
    cost = 5,
    unlocked = true,
    rarity = "silly_godly",
    atlas = 'Jokers',
    pools = { ["Joker"] = true},
    pos = {x = 6, y = 0},
    config = { extra = {} },
    loc_vars = function (self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.m_glass
        return {}
    end,
    calculate = function (self, card, context)
    if context.before and not context.blueprint then
        for _, scored_card in ipairs(context.scoring_hand) do
            scored_card:set_ability('m_glass', nil, true)
            scored_card:set_seal('Red')

            G.E_MANAGER:add_event(Event({
                func = function ()
                    scored_card:juice_up()
                    return true
                end
            }))
        end
    end
end
}

SMODS.Joker {
    key = 'aseprite',
    loc_txt = {
        name = 'Aseprite',
        text = {
        '{C:mult} +71 mult{}',
        '{C:chips} +95 chips{}',
        '{C:mult} X3 mult{}'
    }
},

    rarity = 4,
    cost = 8,
    unlocked = true,
    atlas = 'Jokers',
    pos = {x = 2, y = 1},
    soul_pos = { x = 2, y = 0 },

    config = { extra = {
        Xmult = 3,
        mult = 71,
        chips = 95
    } },

    calculate = function(self, card, context)

        if context.joker_main then
            return {
                mult = card.ability.extra.mult,
                xmult = card.ability.extra.Xmult,
                chips = card.ability.extra.chips
            }
        end
    end
}

SMODS.Joker{
    key = 'joker1',
    loc_txt = {
        name = 'Visual Studio Joker',
        text = {
            'Gives you a {C:mult}2X Mult{}',
            '{C:attention}1 in 2{} chance of {C:red} not triggering{}',
            '{X:mult,C:white}X#1#{} Mult'
        }
    },

    rarity = 2,
    cost = 6,
    unlocked = true,
    atlas = 'Jokers',
    pos = {x = 1, y = 0},

    config = {
        extra = {
            Xmult = 2
        }
    },

    loc_vars = function(self, info_queue, center)
        if center and center.ability and center.ability.extra then
            return {vars = {center.ability.extra.Xmult}}
        end
        return {vars = {0}}
    end,

    calculate = function(self, card, context)

        if context.joker_main then
            if pseudorandom('vs_joker') < 0.5 then
                return {
                    Xmult = card.ability.extra.Xmult
                }
            else
                return {
                    message = "Error!"
                }
            end
        end
    end
}

SMODS.Joker{
    key = 'joker2',
    loc_txt = {
        name = 'Serious Joker',
        text = {
            '+{C:mult}50{} Mult'
        }
    },

    atlas = 'Jokers',
    pos = {x = 3, y = 0},

    rarity = 3,
    cost = 6,
    unlocked = true,
    config = {
        extra = {
            mult = 50
        }
    },

    calculate = function(self, card, context)

        if context.joker_main then
            return {
                mult = card.ability.extra.mult
            }
        end
    end
}

SMODS.Joker{
    key = 'joker3',
    loc_txt = {
        name = 'Funny Joker',
        text = {
            '+{C:chips}100{} Chips'
        }
    },

    atlas = 'Jokers',
    pos = {x = 3, y = 1},
    unlocked = true,
    rarity = 2,
    cost = 6,

    config = {
        extra = {
            chips = 100
        }
    },

    calculate = function(self, card, context)

        if context.joker_main then
            return {
                chips = card.ability.extra.chips
            }
        end
    end
}

SMODS.Joker{
    key = 'GothJoker',
    loc_txt = {
        name = 'Goth Joker',
        text = {
            '+{C:chips}20{} Chips'
        }
    },

    atlas = 'Jokers',
    pos = {x = 4, y = 0},
    unlocked = true,
    rarity = 1,
    cost = 5,

    config = {
        extra = {
            chips = 20
        }
    },

    calculate = function(self, card, context)

        if context.joker_main then
            return {
                chips = card.ability.extra.chips
            }
        end
    end
}

SMODS.Joker {
    key = "Mystery",
    loc_txt = {
        name = 'Mystery Joker',
        text = {
            'Sell this Joker to',
            'obtain a random tag'
        }
    },
    unlocked = true,
    blueprint_compat = false,
    eternal_compat = false,
    rarity = 2,
    cost = 8,
    atlas = 'Jokers',
    pos = { x = 5, y = 0 },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = { type = 'name_text ', set = 'Tag'}
    end,
    calculate = function(self, card, context)
        if context.selling_self then
            G.E_MANAGER:add_event(Event({
                func = (function()
                local tag_key = pseudorandom_element(G.P_TAGS, pseudorandom('Mystery'))
                add_tag(Tag(tag_key.key))
                play_sound('generic1', 0.9 + math.random() * 0.1, 0.8)
                play_sound('holo1', 1.2 + math.random() * 0.1, 0.4)

                return true
                end)
            }))
            return nil, true
        end
    end,
}


SMODS.Joker {
    key = "Grog",
    unlocked = true,
    blueprint_compat = true,
    rarity = 4,
    cost = 6,
    loc_txt = {
        name = 'Grog',
        text = {
            'After selecting blind',
            'Create 1 {C:purple}Soul card{}',
            '{C:grey}if enough room{}',
        },
    },
    atlas = 'Jokers',
    pos = { x = 0, y = 1 },
    soul_pos = { x = 0, y = 0},
    calculate = function(self, card, context)
        if context.setting_blind and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
            G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            G.E_MANAGER:add_event(Event({
                func = (function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMODS.add_card {
                                key = 'c_soul'
                            }
                            G.GAME.consumeable_buffer = 0
                            return true
                        end
                    }))
                    SMODS.calculate_effect({ message = ('Drunk!'), colour = G.C.PURPLE },
                        context.blueprint_card or card)
                    return true
                end)
            }))
            return nil, true
        end
    end,
    locked_loc_vars = function(self, info_queue, card)
        return { vars = { 22 } }
    end,
    check_for_unlock = function(self, args)
        return args.type == 'discover_amount' and #G.P_CENTER_POOLS.Tarot <= args.tarot_count
    end
}

SMODS.Joker {
    key = 'death13',
    atlas = 'Jokers',
    unlocked = true,
    cost = 26,
    rarity = 3,
    loc_txt = {
        name = 'Death 13',
        text = {
            'If no discards used',
            'Select 4 cards to be deleted',
        }
    },
    blueprint_compat = false,
    pos = { x = 4, y = 1},
    calculate = function (self, card, context)
        if context.first_hand_drawn then
            local eval = function() return G.GAME.current_round.discards_used == 0 and not G.RESET_JIGGLES end
            juice_card_until(card, eval, true)
        end
        if context.discard and not context.blueprint and
        G.GAME.current_round.discards_used <= 0 and #context.full_hand == 4 then
            return {
                remove = true,
                delay = 0.45
            }
        end
    end
}

SMODS.Joker{
    key = "fleshprison",
    atlas = "Jokers",
    pos = { x = 1, y = 1},
    unlocked = true,
    loc_txt = {
        name = "Flesh Prison",
        text = {
            "Blind size {C:red}X2{}",
            "After beating the blind",
            "create a {C:attention}Minos Prime{} card",
            "and destroy this Joker"
        }
    },
    rarity = 3,
    cost = 15,
    config = {extra = {mult = 2, triggered = false}},

    loc_vars = function (self, info_queue, center)
        info_queue[#info_queue+1] = G.P_CENTERS.j_silly_Minos
        return {vars = {2}}
    end,

    calculate = function (self, card, context)
        if context.setting_blind and not context.blueprint then
            local mult = card.ability.extra.mult or 2
            G.GAME.blind.chips = G.GAME.blind.chips * mult
            G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
            G.HUD_blind:recalculate()
        end

        if context.end_of_round and not context.blueprint and not context.repetition and not context.individual then
        if not card.ability.extra.triggered and not card.getting_sliced then
            
            card.ability.extra.triggered = true
            card.getting_sliced = true
            
            G.E_MANAGER:add_event(Event({
                func = function ()
                    local minos = create_card(
                        "Joker",
                        G.jokers,
                        nil,
                        nil,
                        nil,
                        nil,
                        "j_silly_Minos"
                    )

                    minos:add_to_deck()
                    G.jokers:emplace(minos)

                    attention_text({
                        text = 'Ah, free... at last...',
                        scale = 0.5,
                        hold = 2,
                        bg = G.C.RED,
                        align = 'tm',
                        major = card
                    })

                    card:start_dissolve()
                    return true
                    
                end
            }))
        end  
    end
end
}

SMODS.Joker{
    key = "fleshpanopticon",
    atlas = "Jokers",
    pos = { x = 8, y = 1},
    unlocked = true,
    loc_txt = {
        name = "Flesh Panoptiocon",
        text = {
            "Blind size {C:red}X2{}",
            "After beating the blind",
            "create a {C:attention}Sisyphus{} card",
            "and destroy this Joker"
        }
    },
    rarity = 3,
    cost = 15,
    config = {extra = {mult = 3, triggered = false}},

    loc_vars = function (self, info_queue, center)
        info_queue[#info_queue+1] = G.P_CENTERS.j_silly_Sisyphus
        return {vars = {3}}
    end,

    calculate = function (self, card, context)
        if context.setting_blind and not context.blueprint then
            local mult = card.ability.extra.mult or 3
            G.GAME.blind.chips = G.GAME.blind.chips * mult
            G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
            G.HUD_blind:recalculate()
        end

        if context.end_of_round and not context.blueprint and not context.repetition and not context.individual then
        if not card.ability.extra.triggered and not card.getting_sliced then
            
            card.ability.extra.triggered = true
            card.getting_sliced = true
            
            G.E_MANAGER:add_event(Event({
                func = function ()
                    local sisyphus = create_card(
                        "Joker",
                        G.jokers,
                        nil,
                        nil,
                        nil,
                        nil,
                        "j_silly_sisyphus"
                    )

                    sisyphus:add_to_deck()
                    G.jokers:emplace(sisyphus)

                    attention_text({
                        text = 'This prison, to hold, me?',
                        scale = 0.5,
                        hold = 2,
                        bg = G.C.RED,
                        align = 'tm',
                        major = card
                    })

                    card:start_dissolve()
                    return true
                    
                end
            }))
        end  
    end
end
}

SMODS.Joker {
    key = "slavespower",
    atlas = 'Jokers',
    loc_txt = {
        name = 'Slaves to Power',
        text = {
            'If played hand is {C:attention}most played hand{}',
            '{C:red}+0.2X mult{}',
            'if not, {C:red}reset.'
        }
    },
    blueprint_compat = true,
    perishable_compat = true,
    rarity = 3,
    unlocked = true,
    cost = 8,
    pos = { x = 5, y = 1 },
    config = { extra = { Xmult_gain = 0.2, Xmult = 1 } },
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.Xmult_gain, card.ability.extra.Xmult } }
    end,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local reset = false
            local play_more_than = (G.GAME.hands[context.scoring_name].played or 0)
            for handname, values in pairs(G.GAME.hands) do
                if handname ~= context.scoring_name and values.played > play_more_than and SMODS.is_poker_hand_visible(handname) then
                    reset = true
                    break
                end
            end
            if reset then
                if card.ability.extra.Xmult > 1 then
                    card.ability.extra.Xmult = 1
                    return {
                        message = ('Reset!')
                    }
                end
            else
                -- See note about SMODS Scaling Manipulation on the wiki
                card.ability.extra.Xmult = card.ability.extra.Xmult + card.ability.extra.Xmult_gain
            end
        end
        if context.joker_main then
            return {
                xmult = card.ability.extra.Xmult
            }
        end
    end,
}

SMODS.Joker {
	key = "fish",
	loc_txt = {
		name = "fish",
		text = {
			"fish"
		}
	},
	config = {
		joker_slots = 1,
	},
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.joker_slots } }
	end,
	rarity = 1,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = false,
	atlas = "Jokers",
	pos = { x = 6, y = 1 },
	cost = 1,
	add_to_deck = function(self, card, from_debuff)
		G.jokers.config.card_limit = G.jokers.config.card_limit + self.config.joker_slots
	end,
	remove_from_deck = function(self, card, from_debuff)
		G.jokers.config.card_limit = G.jokers.config.card_limit - self.config.joker_slots
	end,
    calculate = function(self, card, context)
        if context.joker_main then
            play_sound('silly_fishh')
        end
    end,
}

SMODS.Joker {
    key = 'starplatinum',
    atlas = 'Jokers',
    pos = { x = 7, y = 1 },
    unlocked = true,
    rarity = 3,
    cost = 10,
    loc_txt = {
        name = 'Star Platinum',
        text = {
            'On your {C:attention}final hand{} of the round,',
            'gain {C:blue}+1 hand{} for this round',
            'and receive a {C:purple}random Tarot{} card'
        }
    },
    calculate = function(self, card, context)
        if context.final_hand and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                func = function()
                    G.GAME.current_round.hands_left = G.GAME.current_round.hands_left + 1
                    SMODS.add_card({ set = 'Tarot' })
                    card:juice_up(0.3, 0.5)
                    return true
                end
            }))
            return {
                message = 'Yare Yare!',
                colour = G.C.BLUE
            }
        end
    end
}

SMODS.Joker {
    key = 'shrimp',
    atlas = 'Jokers',
    pos = {x = 7, y = 0},
    unlocked = true,
    rarity = 1,
    cost = 4,
    loc_txt = {
        name = 'Shrimpo',
        text = {
            '{C:attention}...!{}',
        }
    },
    config = { extra = { timer = 0, next_talk = 8 } },
    update = function(self, card, dt)
        card.ability.extra.timer = card.ability.extra.timer + dt
        if card.ability.extra.timer >= card.ability.extra.next_talk then card.ability.extra.timer = 0
            card.ability.extra.next_talk =  math.random(30, 60)

            local lines = {
                "Hey",
                "Don't buy the fish joker, I DO NOT like that man.",
                "My name is not a typo.",
                "Cool shrimp fact #1: There's a lot of different shrimp species.",
                "Cool shrimp fact #2: Shrimps are omnivorous.",
                "Cool shrimp fact #3: XBOX LIVE",
                "Cool shrimp fact #4: Shrimps contain a cancer-fighting mineral.",
                "Cool shrimp fact #5: Shrimp are low in calories, but very high in protein",
                "Cool shrimp fact #6: Some day you'll have to answer for your actions, and god, may not be so merciful.",
            }

            attention_text({
                text = lines[math.random(#lines)],
                scale = 0.5,
                hold = 10,
                major = card
            })
        end
    end
}


SMODS.DrawStep {
    key = 'never_soul',
    order = 50,
    func = function(card)
        if card.config.center.key == "c_never_soul" and (card.config.center.discovered or card.bypass_discovery_center) then
            local scale_mod = 0.05 + 0.05 * math.sin(1.8 * G.TIMERS.REAL) +
                0.07 * math.sin((G.TIMERS.REAL - math.floor(G.TIMERS.REAL)) * math.pi * 14) *
                (1 - (G.TIMERS.REAL - math.floor(G.TIMERS.REAL))) ^ 3
            local rotate_mod = 0.1 * math.sin(1.219 * G.TIMERS.REAL) +
                0.07 * math.sin((G.TIMERS.REAL) * math.pi * 5) * (1 - (G.TIMERS.REAL - math.floor(G.TIMERS.REAL))) ^ 2

            G.shared_soul.role.draw_major = card
            G.shared_soul:draw_shader('dissolve', 0, nil, nil, card.children.center, scale_mod, rotate_mod, nil,
                0.1 + 0.03 * math.sin(1.8 * G.TIMERS.REAL), nil, 0.6)
            G.shared_soul:draw_shader('dissolve', nil, nil, nil, card.children.center, scale_mod, rotate_mod)
        end
    end,
    conditions = { vortex = false, facing = 'front' },
}