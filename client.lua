--[[
    Génère un ID unique pour un frigo basé sur l'identifier du joueur et ses coordonnées
    Format : identifier:x:y:z (coordonnées arrondies)
]]
local function generateFridgeId(identifier, coords)
    local x = math.floor(coords.x + 0.5)
    local y = math.floor(coords.y + 0.5)
    local z = math.floor(coords.z + 0.5)
    return ('%s:%d:%d:%d'):format(identifier, x, y, z)
end

--[[
    Commande : /createfridge [label] [slots] [maxWeight]
    Crée un frigo à la position actuelle du joueur

    Exemples :
    /createfridge                           -> "Frigo", 20 slots, 50000 poids
    /createfridge "Mon Frigo"               -> "Mon Frigo", 20 slots, 50000 poids
    /createfridge "Mon Frigo" 30            -> "Mon Frigo", 30 slots, 50000 poids
    /createfridge "Mon Frigo" 30 100000     -> "Mon Frigo", 30 slots, 100000 poids
]]
RegisterCommand('createfridge', function(source, args)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    -- Paramètres avec valeurs par défaut
    local label = args[1] or 'Frigo'
    local slots = tonumber(args[2]) or 20
    local maxWeight = tonumber(args[3]) or 50000
    local radius = 1.0

    -- Récupère l'identifier du joueur
    local identifier = GetPlayerServerId(PlayerId())

    -- Génère l'ID unique
    local fridgeId = generateFridgeId(identifier, coords)

    -- Demande au serveur de créer le stash
    TriggerServerEvent('fridge:create', fridgeId, label, coords, slots, maxWeight)

    -- Crée la zone ox_target côté client
    exports.ox_target:addSphereZone({
        coords = coords,
        radius = radius,
        debug = true, -- Affiche la zone en debug
        options = {
            {
                name = fridgeId,
                icon = 'fas fa-box-open',
                label = 'Ouvrir ' .. label,
                onSelect = function()
                    TriggerServerEvent('fridge:open', fridgeId)
                end
            }
        }
    })

    -- Affiche les infos pour copier dans le config
    print('^2[FRIGO DEBUG] Frigo créé !^7')
    print('^3Copie cette config :^7')
    print(([[
    {
        id = '%s',
        label = '%s',
        coords = vector3(%.4f, %.4f, %.4f),
        radius = %.1f,
        slots = %d,
        maxWeight = %d,
    },
    ]]):format(fridgeId, label, coords.x, coords.y, coords.z, radius, slots, maxWeight))
end, false)
