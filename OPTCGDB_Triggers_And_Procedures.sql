CREATE TRIGGER ADD_CARD_TO_COLLECTION
AFTER INSERT ON Deck_Card_List 
FOR EACH ROW
BEGIN

    DECLARE user_id INT;
    DECLARE card_id VARCHAR(8);
    DECLARE card_quantity INT;

    SET user_id = (SELECT User_ID FROM User_Deck_List WHERE User_Deck_ID = NEW.User_Deck_ID);
    SET card_id = NEW.Card_ID;
    SET card_quantity = NEW.Quantity;

    IF NOT EXISTS (SELECT 1 FROM Collection WHERE User_ID = user_id AND Card_ID = card_id AND Quantity >= card_quantity) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot add card to deck: insufficient quantity in collection.';
    END IF;
END;

DELIMITER /
CREATE PROCEDURE AddCardToCollection(IN user_id INT, IN card_id VARCHAR(8), IN quantity INT)
BEGIN
    DECLARE existing_quantity INT;

    SELECT Quantity INTO existing_quantity FROM Collection WHERE User_ID = user_id AND Card_ID = card_id;

    IF existing_quantity IS NULL THEN
        INSERT INTO Collection (User_ID, Card_ID, Quantity) VALUES (user_id, card_id, quantity);
    ELSE
        UPDATE Collection SET Quantity = existing_quantity + quantity WHERE User_ID = user_id AND Card_ID = card_id;
    END IF;
END /

DELIMITER /

CREATE PROCEDURE RemoveCardFromCollection(IN user_id INT, IN card_id VARCHAR(8), IN quantity INT)
BEGIN
    DECLARE existing_quantity INT;

    SELECT Quantity INTO existing_quantity FROM Collection WHERE User_ID = user_id AND Card_ID = card_id;

    IF existing_quantity IS NULL OR existing_quantity < quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot remove card from collection: insufficient quantity.';
    ELSE
        UPDATE Collection SET Quantity = existing_quantity - quantity WHERE User_ID = user_id AND Card_ID = card_id;
    END IF;
END /

DELIMITER /
CREATE PROCEDURE AddCardToDeck(IN user_deck_id INT, IN card_id VARCHAR(8), IN quantity INT)
BEGIN
    DECLARE user_id INT;
    DECLARE existing_quantity INT;

    SET user_id = (SELECT User_ID FROM User_Deck_List WHERE User_Deck_ID = user_deck_id);

    SELECT Quantity INTO existing_quantity FROM Collection WHERE User_ID = user_id AND Card_ID = card_id;

    IF existing_quantity IS NULL OR existing_quantity < quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot add card to deck: insufficient quantity in collection.';
    ELSE
        INSERT INTO Deck_Card_List (User_Deck_ID, Card_ID, Quantity) VALUES (user_deck_id, card_id, quantity);
        UPDATE Collection SET Quantity = existing_quantity - quantity WHERE User_ID = user_id AND Card_ID = card_id;
    END IF;
END /

DELIMITER /

CREATE PROCEDURE RemoveCardFromDeck(IN user_deck_id INT, IN card_id VARCHAR(8), IN quantity INT)
BEGIN
    DECLARE user_id INT;
    DECLARE existing_quantity INT;

    SET user_id = (SELECT User_ID FROM User_Deck_List WHERE User_Deck_ID = user_deck_id);

    SELECT Quantity INTO existing_quantity FROM Deck_Card_List WHERE User_Deck_ID = user_deck_id AND Card_ID = card_id;

    IF existing_quantity IS NULL OR existing_quantity < quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot remove card from deck: insufficient quantity in deck.';
    ELSE
        UPDATE Deck_Card_List SET Quantity = existing_quantity - quantity WHERE User_Deck_ID = user_deck_id AND Card_ID = card_id;
        UPDATE Collection SET Quantity = Quantity + quantity WHERE User_ID = user_id AND Card_ID = card_id;
    END IF;
END /

CREATE PROCEDURE UpdateCardQuantityInCollection(IN user_id INT, IN card_id VARCHAR(8), IN new_quantity INT)
BEGIN
    DECLARE existing_quantity INT;

    SELECT Quantity INTO existing_quantity FROM Collection WHERE User_ID = user_id AND Card_ID = card_id;

    IF existing_quantity IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot update quantity: card not found in collection.';
    ELSE
        UPDATE Collection SET Quantity = new_quantity WHERE User_ID = user_id AND Card_ID = card_id;
    END IF;
END /

CREATE PROCEDURE UpdateCardQuantityInDeck(IN user_deck_id INT, IN card_id VARCHAR(8), IN new_quantity INT)
BEGIN   
    DECLARE existing_quantity INT;

    SELECT Quantity INTO existing_quantity FROM Deck_Card_List WHERE User_Deck_ID = user_deck_id AND Card_ID = card_id;

    IF existing_quantity IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot update quantity: card not found in deck.';
    ELSE
        UPDATE Deck_Card_List SET Quantity = new_quantity WHERE User_Deck_ID = user_deck_id AND Card_ID = card_id;
    END IF;
END /

CREATE PROCEDURE GetUserCollection(IN user_id INT)
BEGIN   
    SELECT c.Card_ID, c.Card_Name, c.Cost, c.Color, c.Character_Type, c.Effect, c.Trigger, c.Life, c.Attribute, c.Card_Type, c.Power, c.Rarity, col.Quantity
    FROM Collection col
    JOIN Card c ON col.Card_ID = c.Card_ID
    WHERE col.User_ID = user_id;
END /

CREATE PROCEDURE GetUserDeck(IN user_deck_id INT)
BEGIN   
    SELECT c.Card_ID, c.Card_Name, c.Cost, c.Color, c.Character_Type, c.Effect, c.Trigger, c.Life, c.Attribute, c.Card_Type, c.Power, c.Rarity, dcl.Quantity
    FROM Deck_Card_List dcl
    JOIN Card c ON dcl.Card_ID = c.Card_ID
    WHERE dcl.User_Deck_ID = user_deck_id;
END /

CREATE PROCEDURE TradeCards(IN user_id1 INT, IN card_id1 VARCHAR(8), IN quantity1 INT, IN user_id2 INT, IN card_id2 VARCHAR(8), IN quantity2 INT)
BEGIN
    DECLARE existing_quantity1 INT;
    DECLARE existing_quantity2 INT;

    SELECT Quantity INTO existing_quantity1 FROM Collection WHERE User_ID = user_id1 AND Card_ID = card_id1;
    SELECT Quantity INTO existing_quantity2 FROM Collection WHERE User_ID = user_id2 AND Card_ID = card_id2;

    IF existing_quantity1 IS NULL OR existing_quantity1 < quantity1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User 1 does not have enough of the specified card to trade.';
    ELSEIF existing_quantity2 IS NULL OR existing_quantity2 < quantity2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User 2 does not have enough of the specified card to trade.';
    ELSE
        UPDATE Collection SET Quantity = existing_quantity1 - quantity1 WHERE User_ID = user_id1 AND Card_ID = card_id1;
        UPDATE Collection SET Quantity = existing_quantity2 - quantity2 WHERE User_ID = user_id2 AND Card_ID = card_id2;

        INSERT INTO Collection (User_ID, Card_ID, Quantity) VALUES (user_id1, card_id2, quantity2)
        ON DUPLICATE KEY UPDATE Quantity = Quantity + quantity2;

        INSERT INTO Collection (User_ID, Card_ID, Quantity) VALUES (user_id2, card_id1, quantity1)
        ON DUPLICATE KEY UPDATE Quantity = Quantity + quantity1;
    END IF;
END /