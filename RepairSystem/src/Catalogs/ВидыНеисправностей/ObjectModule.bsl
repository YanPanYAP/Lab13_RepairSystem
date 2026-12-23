Procedure BeforeWrite(Cancel)
    If НормативноеВремя <= 0 Then
        Message("Нормативное время должно быть больше нуля. Укажите время в часах.");
        Cancel = True;
    EndIf;
EndProcedure
