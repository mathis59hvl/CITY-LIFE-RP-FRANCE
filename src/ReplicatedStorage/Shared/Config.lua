local Config = {}

Config.StartingCash = 2500
Config.PayIntervalSeconds = 120
Config.PayAmount = 250
Config.DataStoreName = "CityLifeRPFrance_PlayerData_v1"

Config.Jobs = {
    ["Citoyen"] = { salary = 0 },
    ["Policier"] = { salary = 350 },
    ["Pompier"] = { salary = 350 },
    ["Mecanicien"] = { salary = 275 },
    ["Chauffeur"] = { salary = 300 },
    ["Livreur"] = { salary = 225 },
}

return Config