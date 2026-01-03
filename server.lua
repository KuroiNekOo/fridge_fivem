--[[
    Server - Frigo
    Système de conservation des aliments périssables dans les frigos

    Fonctionnement :
    - ox_inventory utilise un timestamp Unix pour la durabilité (date d'expiration)
    - Quand un item entre dans le frigo, on multiplie le temps restant par le multiplicateur
    - Quand un item sort du frigo, on divise le temps restant pour revenir à la normale
    - Le champ "degrade" est aussi modifié pour que la barre de progression soit correcte
]]

-- Table des IDs de frigos enregistrés
local fridgeIds = {}
local fridges = {}

--[[
    Enregistrement des frigos au démarrage
    Crée un stash ox_inventory pour chaque frigo configuré
]]
-- AddEventHandler('onResourceStart', function(resource)
--     if resource ~= GetCurrentResourceName() then return end

--     for _, fridge in ipairs(fridges) do
--         fridgeIds[fridge.id] = true
--         exports.ox_inventory:RegisterStash(fridge.id, fridge.label, fridge.slots, fridge.maxWeight)
--     end

--     print(('[^2fridge^7] %d frigos enregistrés'):format(#fridges))
-- end)

--[[
    Vérifie si un inventaire est un frigo
    @param invId - L'identifiant de l'inventaire
    @return boolean
]]
local function isFridge(invId)
    return fridgeIds[invId] == true
end

--[[
    Gère la modification de la durabilité quand un item est déplacé

    @param source - ID du joueur
    @param fromInv - Inventaire source
    @param toInv - Inventaire destination
    @param fromSlot - Slot source
    @param toSlot - Slot destination
    @param itemData - Données de l'item (name, metadata, etc.)
]]
local function onItemMoved(source, fromInv, toInv, fromSlot, toSlot, itemData)
    -- Vérifications de base
    if not itemData or not itemData.metadata then return end

    -- Vérifie si c'est un item périssable (a un degrade dans metadata)
    local degrade = itemData.metadata.degrade
    if not degrade then return end

    local fromIsFridge = isFridge(fromInv)
    local toIsFridge = isFridge(toInv)

    -- Si même type d'inventaire (frigo->frigo ou normal->normal), rien à faire
    if fromIsFridge == toIsFridge then return end

    local metadata = itemData.metadata
    local now = os.time()

    -- Si l'item entre dans un frigo
    if toIsFridge then
        --[[
            Item ENTRE dans le frigo
            On étend le temps restant ET le degrade par le multiplicateur
            Cela fait que visuellement la barre descend plus lentement
        ]]
        -- durability est un timestamp indiquant la date d'expiration
        local timeRemaining = metadata.durability - now

        -- Sauvegarde le degrade original pour le restaurer à la sortie
        metadata.originalDegrade = degrade

        -- Multiplie le temps restant et le degrade
        local newTimeRemaining = timeRemaining * Config.DecayMultiplier
        metadata.durability = math.floor(now + newTimeRemaining)
        metadata.degrade = degrade * Config.DecayMultiplier
        metadata.fridgeMultiplied = true

    -- Si l'item sort d'un frigo
    elseif fromIsFridge and metadata.fridgeMultiplied then
        --[[
            Item SORT du frigo
            On divise le temps restant par le multiplicateur pour revenir à la normale
            On restaure le degrade original
        ]]
        -- durability est un timestamp indiquant la date d'expiration
        local timeRemaining = metadata.durability - now

        -- Divise le temps restant
        local newTimeRemaining = timeRemaining / Config.DecayMultiplier
        metadata.durability = math.floor(now + newTimeRemaining)

        -- Restaure le degrade original
        metadata.degrade = metadata.originalDegrade or (metadata.degrade / Config.DecayMultiplier)
        metadata.originalDegrade = nil
        metadata.fridgeMultiplied = nil
    end

    -- Met à jour les metadata de l'item dans l'inventaire destination
    exports.ox_inventory:SetMetadata(toInv, toSlot, metadata)
end

--[[
    Hook ox_inventory sur les mouvements d'items
    Intercepte chaque déplacement pour appliquer la logique de conservation
]]
exports.ox_inventory:registerHook('swapItems', function(payload)
    if payload.fromSlot and payload.toInventory then
        -- Extrait les IDs d'inventaire (peuvent être des tables ou des valeurs directes)
        local fromInv = type(payload.fromInventory) == 'table' and payload.fromInventory.id or payload.fromInventory
        local toInv = type(payload.toInventory) == 'table' and payload.toInventory.id or payload.toInventory

        -- payload.fromSlot contient déjà les données de l'item (pas un numéro)
        local item = type(payload.fromSlot) == 'table' and payload.fromSlot or nil
        local fromSlotNum = item and item.slot or payload.fromSlot

        if item then
            -- Délai pour laisser ox_inventory finir le swap avant de modifier les metadata
            SetTimeout(100, function()
                onItemMoved(payload.source, fromInv, toInv, fromSlotNum, payload.toSlot, item)
            end)
        end
    end

    return true -- Autorise le mouvement
end, {})

--[[
    Event pour ouvrir un frigo
    Appelé depuis le client quand le joueur interagit avec un frigo
]]
RegisterNetEvent('fridge:open', function(fridgeId)
    local src = source

    if not fridgeIds[fridgeId] then
        print(('[^1fridge^7] Tentative d\'ouverture d\'un frigo invalide: %s'):format(fridgeId))
        return
    end

    -- Ouvre le stash du frigo pour le joueur
    exports.ox_inventory:forceOpenInventory(src, 'stash', fridgeId)
end)

--[[
    Event pour créer un frigo dynamiquement (debug)
    Appelé depuis le client avec la commande /createfridge
]]
RegisterNetEvent('fridge:create', function(fridgeId, label, coords, slots, maxWeight)
    local src = source

    -- Vérifie si le frigo existe déjà
    if fridgeIds[fridgeId] then
        print(('[^3fridge^7] Frigo déjà existant: %s'):format(fridgeId))
        return
    end

    -- Enregistre le nouveau frigo
    fridgeIds[fridgeId] = true
    exports.ox_inventory:RegisterStash(fridgeId, label, slots, maxWeight)

    print(('[^2fridge^7] Nouveau frigo créé: %s (%s)'):format(fridgeId, label))
end)
