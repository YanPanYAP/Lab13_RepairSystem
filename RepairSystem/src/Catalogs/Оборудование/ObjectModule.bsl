Procedure BeforeWrite(Cancel)
    If DataExchange.Load Then
        Return;
    EndIf;

    ИнвентарныйНомер = TrimAll(ИнвентарныйНомер);
    If Not ValueIsFilled(ИнвентарныйНомер) Then
        Message("Заполните инвентарный номер оборудования.");
        Cancel = True;
        Return;
    EndIf;

    // Сериализуем проверку и запись, чтобы два сеанса не заняли один номер.
    DataLock = New DataLock;
    LockItem = DataLock.Add("Catalog.Оборудование");
    LockItem.Mode = DataLockMode.Exclusive;
    DataLock.Lock();

    Query = New Query;
    Query.Text = "SELECT TOP 1
    | Equipment.Ref
    |FROM Catalog.Оборудование AS Equipment
    |WHERE Equipment.ИнвентарныйНомер = &InventoryNumber
    | AND Equipment.Ref <> &CurrentRef";
    Query.SetParameter("InventoryNumber", ИнвентарныйНомер);
    Query.SetParameter("CurrentRef", Ref);
    If Not Query.Execute().IsEmpty() Then
        Message("Инвентарный номер " + ИнвентарныйНомер + " уже занят другим оборудованием.");
        Cancel = True;
    EndIf;
EndProcedure
