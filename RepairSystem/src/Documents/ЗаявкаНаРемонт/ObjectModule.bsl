#If Server Or ExternalConnection Then

#Region EventHandlers

Procedure Posting(Cancel, Mode)
    If Not ValueIsFilled(Оборудование) Or Not ValueIsFilled(ВидНеисправности)
        Or Not ValueIsFilled(Исполнитель) Or Not ValueIsFilled(Статус) Then
        ShowValidationError(NStr("en = 'Заполните оборудование, неисправность, исполнителя и статус.'"), "Оборудование");
        Cancel = True;
        Return;
    EndIf;
    If СтоимостьРемонта < 0 Then
        ShowValidationError(NStr("en = 'Стоимость не может быть отрицательной.'"), "СтоимостьРемонта");
        Cancel = True;
        Return;
    EndIf;
    If ValueIsFilled(ДатаНачала) And ValueIsFilled(ДатаЗавершения)
        And ДатаЗавершения < ДатаНачала Then
        ShowValidationError(NStr("en = 'Дата завершения раньше начала ремонта.'"), "ДатаЗавершения");
        Cancel = True;
        Return;
    EndIf;
    RegisterRecords.ВремяВыполненияЗаявок.Write = True;
    RegisterRecords.ВремяВыполненияЗаявок.Clear();
    If Статус = Enums.СтатусыРемонта.Выполнена Then
        If Not ValueIsFilled(ДатаНачала) Or Not ValueIsFilled(ДатаЗавершения) Then
            ShowValidationError(NStr("en = 'Для завершения ремонта заполните обе даты.'"), "ДатаНачала");
            Cancel = True;
            Return;
        EndIf;
        Record = RegisterRecords.ВремяВыполненияЗаявок.Add();
        Record.Заявка = Ref;
        Record.Исполнитель = Исполнитель;
        Record.ВремяВЧасах = Round((ДатаЗавершения - ДатаНачала) / 3600, 2);
    EndIf;
    RecordStatusHistory(Cancel);
EndProcedure

#EndRegion

#Region Private

Procedure RecordStatusHistory(Cancel)
    // Posting runs in a transaction. Serialize history reads and writes per request.
    HistoryLock = New DataLock;
    LockItem = HistoryLock.Add("InformationRegister.СтатусыЗаявок");
    LockItem.SetValue("Заявка", Ref);
    LockItem.Mode = DataLockMode.Exclusive;
    Try
        HistoryLock.Lock();
    Except
        ShowValidationError(NStr("en = 'Не удалось заблокировать историю заявки. Повторите проведение.'"), "Статус");
        Cancel = True;
        Return;
    EndTry;

    NextEventOrder = 1;
    Query = New Query;
    Query.Text = "SELECT FIRST 1
    | History.Статус AS Status, History.Исполнитель AS Employee,
    | History.ПорядокСобытия AS EventOrder
    |FROM InformationRegister.СтатусыЗаявок AS History
    |WHERE History.Заявка = &Request
    |ORDER BY History.ПорядокСобытия DESC, History.Period DESC, History.Событие DESC";
    Query.SetParameter("Request", Ref);
    Selection = Query.Execute().Select();
    If Selection.Next() Then
        If Selection.Status = Статус And Selection.Employee = Исполнитель Then
            Return;
        EndIf;
        NextEventOrder = Selection.EventOrder + 1;
    EndIf;
    Record = InformationRegisters.СтатусыЗаявок.CreateRecordManager();
    Record.Period = CurrentSessionDate();
    Record.Заявка = Ref;
    Record.Событие = String(New UUID);
    Record.ПорядокСобытия = NextEventOrder;
    Record.Статус = Статус;
    Record.Исполнитель = Исполнитель;
    Record.Write();
EndProcedure

Procedure ShowValidationError(Text, FieldName)
    Notification = New UserMessage;
    Notification.Text = Text;
    Notification.Field = FieldName;
    Notification.SetData(ThisObject);
    Notification.Message();
EndProcedure

#EndRegion

#EndIf
