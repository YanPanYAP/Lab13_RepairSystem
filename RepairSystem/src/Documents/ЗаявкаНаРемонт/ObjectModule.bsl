Procedure Posting(Cancel, Mode)
    If Not ValueIsFilled(Оборудование) Or Not ValueIsFilled(ВидНеисправности)
        Or Not ValueIsFilled(Исполнитель) Or Not ValueIsFilled(Статус) Then
        Message("Заполните оборудование, неисправность, исполнителя и статус.");
        Cancel = True;
        Return;
    EndIf;
    If СтоимостьРемонта < 0 Then
        Message("Стоимость не может быть отрицательной.");
        Cancel = True;
        Return;
    EndIf;
    If ValueIsFilled(ДатаНачала) And ValueIsFilled(ДатаЗавершения)
        And ДатаЗавершения < ДатаНачала Then
        Message("Дата завершения раньше начала ремонта.");
        Cancel = True;
        Return;
    EndIf;
    RegisterRecords.ВремяВыполненияЗаявок.Write = True;
    RegisterRecords.ВремяВыполненияЗаявок.Clear();
    If Статус = Enums.СтатусыРемонта.Выполнена Then
        If Not ValueIsFilled(ДатаНачала) Or Not ValueIsFilled(ДатаЗавершения) Then
            Message("Для завершения ремонта заполните обе даты.");
            Cancel = True;
            Return;
        EndIf;
        Record = RegisterRecords.ВремяВыполненияЗаявок.Add();
        Record.Заявка = Ref;
        Record.Исполнитель = Исполнитель;
        Record.ВремяВЧасах = Round((ДатаЗавершения - ДатаНачала) / 3600, 2);
    EndIf;
    RecordStatusHistory();
EndProcedure

Procedure RecordStatusHistory()
    Query = New Query;
    Query.Text = "SELECT FIRST 1
    | History.Статус AS Status, History.Исполнитель AS Employee
    |FROM InformationRegister.СтатусыЗаявок AS History
    |WHERE History.Заявка = &Request
    |ORDER BY History.Period DESC";
    Query.SetParameter("Request", Ref);
    Selection = Query.Execute().Select();
    If Selection.Next() Then
        If Selection.Status = Статус And Selection.Employee = Исполнитель Then
            Return;
        EndIf;
    EndIf;
    Record = InformationRegisters.СтатусыЗаявок.CreateRecordManager();
    Record.Period = CurrentDate();
    Record.Заявка = Ref;
    Record.Событие = String(New UUID);
    Record.Статус = Статус;
    Record.Исполнитель = Исполнитель;
    Record.Write();
EndProcedure
