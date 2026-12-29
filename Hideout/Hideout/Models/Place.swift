import Foundation

/// A place on the map, with the picture and color its postcard uses and the roles people play there.
struct Place: Equatable {
  let name: String
  let symbol: String
  let color: UInt32
  let roles: [String]

  init(name: String, symbol: String, color: UInt32, roles: [String] = []) {
    self.name = name
    self.symbol = symbol
    self.color = color
    self.roles = roles
  }

  static func named(_ name: String) -> Place {
    all.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
      ?? Place(name: name, symbol: "mappin.and.ellipse", color: 0xE5382D)
  }

  static let all: [Place] = [
    .init(name: "Lodge", symbol: "bed.double.fill", color: 0xB5562F,
          roles: ["Innkeeper", "Weekend guest", "Trail guide", "Handyperson", "Cook", "Bellhop", "Birdwatcher"]),
    .init(name: "Clinic", symbol: "cross.case.fill", color: 0xD8433B,
          roles: ["Nurse", "Receptionist", "Patient", "Doctor", "Parent", "Lab helper", "Cleaner"]),
    .init(name: "Bakery", symbol: "birthday.cake.fill", color: 0xB8894A,
          roles: ["Head baker", "Cake decorator", "Cashier", "Regular customer", "Delivery driver", "Apprentice", "Birthday host"]),
    .init(name: "Diner", symbol: "fork.knife", color: 0xC2452D,
          roles: ["Server", "Short-order cook", "Dishwasher", "Truck driver", "Family with kids", "Owner", "Night-shift worker"]),
    .init(name: "Art Class", symbol: "paintpalette.fill", color: 0x3E5C76,
          roles: ["Teacher", "Beginner", "Sculptor", "Painter", "Class assistant", "Photographer", "Supplies clerk"]),
    .init(name: "Market Stall", symbol: "cart.fill", color: 0x3F8F4F,
          roles: ["Stall keeper", "Shopper", "Grower", "Basket carrier", "Neighbor vendor", "Market organizer", "Cheese taster"]),
    .init(name: "Lakeshore", symbol: "beach.umbrella.fill", color: 0x1E9BB3,
          roles: ["Swimmer", "Angler", "Canoe renter", "Lifeguard", "Picnicker", "Ranger", "Dock builder"]),
    .init(name: "Cinema", symbol: "popcorn.fill", color: 0xA62B34,
          roles: ["Moviegoer", "Usher", "Snack seller", "Projectionist", "Film critic", "Manager", "Kids' party host"]),
    .init(name: "Fairground", symbol: "balloon.2.fill", color: 0xD9482B,
          roles: ["Game booth runner", "Prize winner", "Juggler", "Parent", "Ticket seller", "Food truck cook", "Balloon twister"]),
    .init(name: "Airport", symbol: "airplane", color: 0x2F78A8,
          roles: ["Traveler", "Pilot", "Baggage handler", "Gate agent", "Janitor", "Family greeter", "Shop clerk"]),
    .init(name: "Coffee Shop", symbol: "cup.and.saucer.fill", color: 0x7A4B2E,
          roles: ["Barista", "Student", "Regular", "Owner", "Remote worker", "Pastry baker", "Busser"]),
    .init(name: "Gym", symbol: "dumbbell.fill", color: 0x39434D,
          roles: ["Trainer", "Runner", "Yoga teacher", "Front desk clerk", "New member", "Weightlifter", "Cleaner"]),
    .init(name: "Library", symbol: "books.vertical.fill", color: 0x7B5B33,
          roles: ["Librarian", "Reader", "Volunteer", "Storyteller", "Student", "Computer helper", "Book club member"]),
    .init(name: "Museum", symbol: "building.columns.fill", color: 0x8A7348,
          roles: ["Tour guide", "Visitor", "Curator", "Guard", "School group leader", "Gift shop clerk", "Art restorer"]),
    .init(name: "Zoo", symbol: "pawprint.fill", color: 0x5B8C3A,
          roles: ["Zookeeper", "Visitor", "Vet", "Snack vendor", "Photographer", "Garden caretaker", "Ticket taker"]),
    .init(name: "Amusement Park", symbol: "ticket.fill", color: 0xE0692A,
          roles: ["Ride operator", "Thrill seeker", "Mascot", "Parent", "Map seller", "Mechanic", "First-timer"]),
    .init(name: "Ferry Dock", symbol: "ferry.fill", color: 0x1F6F8B,
          roles: ["Captain", "Commuter", "Deckhand", "Ticket checker", "Tourist", "Cyclist", "Café worker"]),
    .init(name: "Bowling Alley", symbol: "figure.bowling", color: 0x1F6B45,
          roles: ["League bowler", "Shoe clerk", "Party host", "Beginner", "Coach", "Counter worker", "Pin mechanic"]),
    .init(name: "Subway", symbol: "tram.fill", color: 0x4A5A66,
          roles: ["Commuter", "Driver", "Station agent", "Tourist", "Musician", "Cleaner", "Student"]),
    .init(name: "Barbershop", symbol: "scissors", color: 0x4F9A7E,
          roles: ["Barber", "Customer", "Apprentice", "Parent", "Receptionist", "Waiting regular", "First haircut kid"]),
    .init(name: "Toy Workshop", symbol: "teddybear.fill", color: 0x27517A,
          roles: ["Toymaker", "Painter", "Inventor", "Woodworker", "Apprentice", "Packer", "Visiting child"]),
    .init(name: "Fire Station", symbol: "flame.fill", color: 0xCF3A22,
          roles: ["Firefighter", "Chief", "Dispatcher", "Trainee", "Medic", "School visitor", "Mechanic"]),
    .init(name: "Summer Camp", symbol: "flag.fill", color: 0x7A2E35,
          roles: ["Counselor", "Camper", "Camp director", "Cook", "Swim coach", "Craft leader", "Nurse"]),
    .init(name: "Arcade", symbol: "gamecontroller.fill", color: 0xC9583F,
          roles: ["Prize counter clerk", "High scorer", "Technician", "Parent", "First visitor", "Cashier", "Birthday guest"]),
    .init(name: "Concert", symbol: "guitars.fill", color: 0x9A3B26,
          roles: ["Singer", "Drummer", "Fan", "Sound engineer", "Merch seller", "Usher", "Photographer"]),
    .init(name: "Talent Show", symbol: "music.mic", color: 0xC27A12,
          roles: ["Host", "Judge", "Magician", "Dancer", "Stagehand", "Audience member", "Juggler"]),
    .init(name: "Farm", symbol: "carrot.fill", color: 0x6B7A2A,
          roles: ["Farmer", "Farmhand", "Visitor", "Vet", "Harvest helper", "Beekeeper", "Tractor driver"]),
    .init(name: "Camping Site", symbol: "tent.2.fill", color: 0x47703B,
          roles: ["Camper", "Scout leader", "Ranger", "Hiker", "Camp cook", "Stargazer", "Troop newcomer"]),
    .init(name: "Aquarium", symbol: "fish.fill", color: 0x18839A,
          roles: ["Diver", "Marine biologist", "Visitor", "Guide", "Tank cleaner", "Volunteer", "Snack seller"]),
    .init(name: "Ice Rink", symbol: "snowflake", color: 0x3D6FB0,
          roles: ["Skater", "Coach", "Rental clerk", "Beginner", "Marshal", "Hockey player", "Parent"]),
  ]
}
