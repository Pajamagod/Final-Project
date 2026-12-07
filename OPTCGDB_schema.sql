CREATE TABLE Card (
    Card_ID VARCHAR(7) NOT NULL PRIMARY KEY,
    Card_Name VARCHAR(50) NOT NULL,
    Cost TINYINT NOT NULL,
    Color ENUM('Red', 'Blue', 'Yellow', 'Green', 'Purple', 'Black', 'Red/Green', 'Red/Blue','Red/Yellow', 'Red/Purple', 'Red/Black', 'Blue/Green', 'Blue/Yellow', 'Blue/Purple', 'Blue/Black', 'Yellow/Green', 'Yellow/Purple', 'Yellow/Black', 'Purple/Green', 'Purple/Black', 'Black/Green') NOT NULL,
    Character_Type VARCHAR(255),
    Effect TEXT,
    Trigger TEXT,
    Life ENUM('1','2','3','4','5','6','7','8','9','10'),
    Attribute ENUM('Slash', 'Strike' ,'Ranged', 'Special', 'Wisdom', '?', 'Slash/Strike', 'Slash/Ranged', 'Slash/Special', 'Slash/Wisdom', 'Slash/?', 'Strike/Ranged', 'Strike/Special', 'Strike/Wisdom', 'Strike/?', 'Ranged/Special', 'Ranged/Wisdom', 'Ranged/?', 'Special/Wisdom', 'Special/?', 'Wisdom/?') NOT NULL,
    Card_Type ENUM('Character', 'Leader','Event', 'Stage', 'DON!!') NOT NULL,
    Power SMALLINT,
    Rarity ENUM('Common', 'Uncommon', 'Rare', 'Leader', 'Super Rare', 'Parallel (Alt Art)', 'Special Rare', 'Secret Rare', 'Manga Rare', 'DON!! (Standard)', 'Gold DON!!', 'Flagship Battle', 'Promo / Magazine', 'Serialized', 'Premium Bandai') NOT NULL
)

CREATE TABLE User (
    User_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Password VARCHAR(255) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)

CREATE Table Collection (
    Collection_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    User_ID INT NOT NULL,
    Card_ID VARCHAR(7) NOT NULL,
    Quantity INT NOT NULL DEFAULT 1,
    FOREIGN KEY (User_ID) REFERENCES User(User_ID),
    FOREIGN KEY (Card_ID) REFERENCES Card(Card_ID)
)

CREATE TABLE User_Deck_List(
    User_Deck_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    User_ID INT NOT NULL,
    Deck_Name VARCHAR(50) NOT NULL,
    FOREIGN KEY (User_ID) REFERENCES User(User_ID)
)

CREATE TABLE Deck_Card_List(
    Deck_Card_ID INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    User_Deck_ID INT NOT NULL,
    Card_ID VARCHAR(7) NOT NULL,
    Quantity INT NOT NULL DEFAULT 1,
    FOREIGN KEY (User_Deck_ID) REFERENCES User_Deck_List(User_Deck_ID),
    FOREIGN KEY (Card_ID) REFERENCES Card(Card_ID)
    ADD CONSTRAINT Quantity_Check CHECK (Quantity > 0 AND Quantity <= 4)
)