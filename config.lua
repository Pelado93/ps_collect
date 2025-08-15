Config = {}

---------------------------------
-- settings
---------------------------------
Config.DistanceSpawn = 20.0
Config.FadeIn = true

---------------------------------
-- texts
---------------------------------
Config.Texts = {
    npc_name = "Collector",
    target_label = "Talk to Collector",
    dialogs = {
        initial = {
            title = "Collector's Missions",
            message = "Hello! I have a job for you, are you interested?"
        },
        continue = {
            title = "Collector's Missions",
            message = "Hello again! Shall we continue with your current mission?"
        },
        error = {
            title = "Delivery Error",
            message = "I don't think you have what I asked for..."
        },
        success = {
            title = "Successful Delivery!",
            message = "Thank you so much for bringing me what I asked for! Here's your reward.",
            next_level = "Would you like to help me with something else?"
        }
    },
    buttons = {
        yes = "Yes",
        no = "No",
        already_have = "I have them",
        will_search = "I'll go find them",
        cant_now = "Not right now",
        come_back = "Sorry, I'll come back later",
        continue = "Continue mission",
        maybe_later = "Maybe later",
        thanks = "Thanks!",
        next_mission = "Sure!"
    },
    notifications = {
        error = {
            title = "Error",
            missing_items = "You don't have all the required items",
            wrong_level = "You can't complete this level yet"
        },
        success = {
            title = "Success!",
            completed = "You completed level %s and received $%s"
        }
    }
}

---------------------------------
-- npc locations
---------------------------------
Config.NPCLocations = {
    {
        name = 'Collector NPC',
        npcmodel = `u_m_m_bht_skinnersearch`,
        npccoords = vector4(461.28, 2205.06, 245.93, 8.57),
        showblip = true
    },
}
Config.Blip = {
    sprite = -164117130,
}

---------------------------------
-- collection levels
---------------------------------
Config.CollectionLevels = {
    {
        level = 1,
        title = "Level 1 - Basic Supplies",
        name = "Level 1 - Basic Supplies",
        description = "I need some supplies for my journey",
        required_items = {
            { item = "water", amount = 2, label = "Fresh Water" },
            { item = "bread", amount = 1, label = "Bread" }
        },
        reward = 1
    },
    {
        level = 2,
        title = "Level 2 - Camp Essentials",
        name = "Level 2 - Camp Essentials",
        description = "I'm setting up camp and need some essentials",
        required_items = {
            { item = "water", amount = 3, label = "Fresh Water" },
            { item = "bread", amount = 5, label = "Bread" },
        },
        reward = 2
    }
} 