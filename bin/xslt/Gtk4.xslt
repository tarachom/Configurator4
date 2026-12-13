<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output method="text" indent="yes" />

  <xsl:template name="License">
/*
Copyright (C) 2019-2026 TARAKHOMYN YURIY IVANOVYCH
All rights reserved.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

/*
Автор:    Тарахомин Юрій Іванович
Адреса:   Україна, м. Львів
Сайт:     accounting.org.ua
*/
  </xsl:template>

  <xsl:template name="Function_FuncToField">
    <xsl:choose>
        <xsl:when test="Type = 'string'">FuncToField = "LOWER"</xsl:when>
        <xsl:otherwise>FuncToField = "TO_CHAR", FuncToField_Param1 = "''"</xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Для задання значення поля -->
  <xsl:template name="FieldValue">
    <xsl:param name="ConfTypeName" />
    <xsl:choose>
        <xsl:when test="Type = 'pointer' or Type = 'composite_pointer'">
            <xsl:text>Fields["</xsl:text><xsl:value-of select="Name"/><xsl:text>"].ToString()</xsl:text>
        </xsl:when>
        <xsl:when test="Type = 'enum'">
            <xsl:text>Перелічення.ПсевдонімиПерелічення.</xsl:text><xsl:value-of select="substring-after(Pointer, '.')"/><xsl:text>_Alias((</xsl:text>
            <xsl:value-of select="Pointer"/><xsl:text>)(Fields[</xsl:text><xsl:value-of select="$ConfTypeName"/><xsl:text>_Const.</xsl:text><xsl:value-of select="Name"/>
            <xsl:text>] != DBNull.Value ? Fields[</xsl:text><xsl:value-of select="$ConfTypeName"/><xsl:text>_Const.</xsl:text><xsl:value-of select="Name"/><xsl:text>] : 0) )</xsl:text>
        </xsl:when>
        <xsl:when test="Type = 'boolean'">
            <xsl:text>(Fields[</xsl:text><xsl:value-of select="$ConfTypeName"/><xsl:text>_Const.</xsl:text><xsl:value-of select="Name"/><xsl:text>] != DBNull.Value &amp;&amp; (bool)Fields[</xsl:text><xsl:value-of select="$ConfTypeName"/><xsl:text>_Const.</xsl:text><xsl:value-of select="Name"/><xsl:text>]) ? "Так" : ""</xsl:text>
        </xsl:when>
        <xsl:otherwise>
            <xsl:text>Fields[</xsl:text><xsl:value-of select="$ConfTypeName"/><xsl:text>_Const.</xsl:text><xsl:value-of select="Name"/>]<xsl:text>.ToString()</xsl:text>
        </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="FieldValueReg">
    <xsl:param name="VarName" />
    <xsl:choose>
        <xsl:when test="Type = 'pointer' or Type = 'composite_pointer'">
            <xsl:value-of select="$VarName"/>.<xsl:value-of select="Name"/><xsl:text>.Name</xsl:text>
        </xsl:when>
        <xsl:when test="Type = 'enum'">
            <xsl:text>Перелічення.ПсевдонімиПерелічення.</xsl:text>
            <xsl:value-of select="substring-after(Pointer, '.')"/>_Alias(<xsl:value-of select="$VarName"/>.<xsl:value-of select="Name"/><xsl:text>)</xsl:text>
        </xsl:when>
        <xsl:when test="Type = 'boolean'">
            <xsl:value-of select="$VarName"/>.<xsl:value-of select="Name"/><xsl:text> ? "Так" : ""</xsl:text>
        </xsl:when>
        <xsl:when test="Type = 'date'">
            <xsl:value-of select="$VarName"/>.<xsl:value-of select="Name"/><xsl:text>.ToString("dd.MM.yyyy")</xsl:text>
        </xsl:when>
        <xsl:when test="Type = 'time'">
            <xsl:value-of select="$VarName"/>.<xsl:value-of select="Name"/><xsl:text>.ToString(@"hh\:mm\:ss")</xsl:text>
        </xsl:when>
        <xsl:otherwise>
            <xsl:value-of select="$VarName"/>.<xsl:value-of select="Name"/><xsl:text>.ToString()</xsl:text>
        </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Для формування фільтрів -->
  <xsl:template name="CreateFilter">
    <xsl:param name="ConfTypeName" />
        <xsl:if test="count(Fields/Field[FilterField = 'True']) != 0">
            List&lt;FilterControl.FilterListItem&gt; filterList = [];
            <xsl:for-each select="Fields/Field[FilterField = 'True']">
            { /* <xsl:value-of select="Name"/>, <xsl:value-of select="Type"/> */
                <xsl:variable name="Field" select="concat($ConfTypeName, '_Const.', Name)" />
                Switch sw = Switch.New();
                <xsl:choose>
                    <xsl:when test="Type = 'string'">
                        Entry <xsl:value-of select="Name"/> = Entry.New();
                        <xsl:value-of select="Name"/>.WidthRequest = 300;
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, <xsl:value-of select="Name"/>.GetText());
                    </xsl:when>
                    <xsl:when test="Type = 'boolean'">
                        CheckButton <xsl:value-of select="Name"/> = CheckButton.New();
                        <xsl:value-of select="Name"/>.OnActivate += (_, _) =&gt; sw.Active = <xsl:value-of select="Name"/>.Active;
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, <xsl:value-of select="Name"/>.Active);
                    </xsl:when>
                    <xsl:when test="Type = 'integer'">
                        IntegerControl <xsl:value-of select="Name"/> = IntegerControl.New();
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, <xsl:value-of select="Name"/>.Value);
                    </xsl:when>
                    <xsl:when test="Type = 'numeric'">
                        NumericControl <xsl:value-of select="Name"/> = NumericControl.New();
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, <xsl:value-of select="Name"/>.Value);
                    </xsl:when>
                    <xsl:when test="Type = 'date' or Type = 'datetime'">
                        DateTimeControl <xsl:value-of select="Name"/> = DateTimeControl.New();
                        <xsl:if test="Type = 'date'">
                            <xsl:value-of select="Name"/>.OnlyDate = true;
                        </xsl:if>
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, <xsl:value-of select="Name"/>.Value);
                    </xsl:when>
                    <xsl:when test="Type = 'time'">
                        TimeControl <xsl:value-of select="Name"/> = TimeControl.New();
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, <xsl:value-of select="Name"/>.Value);
                    </xsl:when>
                    <xsl:when test="Type = 'pointer'">
                        <xsl:value-of select="substring-after(Pointer, '.')"/>_PointerControl <xsl:value-of select="Name"/> = <xsl:value-of select="substring-after(Pointer, '.')"/>_PointerControl.New();
                        <xsl:value-of select="Name"/>.Caption = "";
                        <xsl:value-of select="Name"/>.AfterSelectFunc = () =&gt; sw.Active = true;
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.Empty, <xsl:value-of select="Name"/>.Pointer.ToSqlWhere(), true);  
                    </xsl:when>
                    <xsl:when test="Type = 'enum'">
                        DropDownControl <xsl:value-of select="Name"/> = DropDownControl.NewWithValues(ПсевдонімиПерелічення.<xsl:value-of select="substring-after(Pointer, '.')"/>_Dict());
                        <xsl:value-of select="Name"/>.MarginStart = 5;
                        <xsl:value-of select="Name"/>.OnСhanged = () =&gt; sw.Active = true;
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, (int)ПсевдонімиПерелічення.<xsl:value-of select="substring-after(Pointer, '.')"/>_FindByName(<xsl:value-of select="Name"/>.Value));
                    </xsl:when>
                    <xsl:otherwise>
                        Label <xsl:value-of select="Name"/> = Label.New("<xsl:value-of select="Type"/>");
                        Where get() =&gt; new(<xsl:value-of select="$Field"/>, Comparison.EQ, new());
                    </xsl:otherwise>
                </xsl:choose>
                filterList.Add(new(get, sw));
                form.Filter.Append("<xsl:value-of select="normalize-space(Caption)"/>:", <xsl:value-of select="Name"/>, sw);
            }
            </xsl:for-each>
            form.Filter.GetWhere = () =&gt;
            {
                form.WhereList = filterList.Where(f =&gt; f.IsOn.Active).Select(f =&gt; f.GetWhereFunc()).ToList();
                return form.WhereList.Count != 0;
            };
        </xsl:if>
  </xsl:template>

  <xsl:template name="AddColumnImage">
    <xsl:param name="RowType" />
            //Image
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.SetChild(ImageTablePartCell.New());
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is ImageTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["#image"] = ()=&gt; cell.SetImage(row.DeletionLabel ? InterfaceGtk4.Icon.ForTabularLists.Delete : InterfaceGtk4.Icon.ForTabularLists.Normal)).Invoke(); <!-- Назва поля починається з #, так як це службове поле. Реальне поле не може так називатися -->
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#image"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("", factory);
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnImageLabel">
    <xsl:param name="RowType" />
    <xsl:param name="Field" />
        <xsl:if test="$Field">
            //Image+Label
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.SetChild(ImageLabelTablePartCell.New());
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is ImageLabelTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["#image+label"] = ()=&gt;
                            cell.SetImageAndText(row.DeletionLabel ? InterfaceGtk4.Icon.ForTabularLists.Delete : InterfaceGtk4.Icon.ForTabularLists.Normal, row.Fields["<xsl:value-of select="$Field/Name"/>"])
                        ).Invoke(); <!-- Назва поля починається з #, так як це службове поле. Реальне поле не може так називатися -->
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#image+label"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("<xsl:value-of select="$Field/Caption"/>", factory);
                column.Resizable = true;
                <xsl:if test="$Field/Size != '0'">column.FixedWidth = <xsl:value-of select="$Field/Size"/>;</xsl:if>
                form.Grid.AppendColumn(column);
            }
        </xsl:if>
  </xsl:template>

  <xsl:template name="AddColumnSpend">
            //Spend
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.SetChild(ImageTablePartCell.New());
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is ImageTablePartCell cell &amp;&amp; listItem.Item is DocumentRowJournal row)
                        (row.Update["#spend"] = ()=&gt; cell.SetImage(row.Spend ? InterfaceGtk4.Icon.ForInformation.Check : null)).Invoke(); <!-- Назва поля починається з #, так як це службове поле. Реальне поле не може так називатися -->
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is DocumentRowJournal row)
                        row.Update["#spend"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("", factory);
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnIncome">
            //Income
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    var cell = LabelTablePartCell.New();
                    cell.Halign = Align.Center;
                    listItem.Child = cell;
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is LabelTablePartCell cell &amp;&amp; listItem.Item is RegisterAccumulationRowJournal row)
                        (row.Update["#income"] = ()=&gt; cell.SetText(row.Income ? "+" : "-")).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is RegisterAccumulationRowJournal row)
                        row.Update["#income"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("Рух", factory);
                column.Resizable = true;
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnPeriod">
        <xsl:param name="RowType" />
            //Period
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.Child = LabelTablePartCell.New();
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is LabelTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["#period"] = ()=&gt; cell.SetText(row.Period)).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#period"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("Період", factory);
                column.Resizable = true;
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnOwner">
        <xsl:param name="RowType" />
            //Owner
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.Child = LabelTablePartCell.New();
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is LabelTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["#owner"] = ()=&gt; cell.SetText(row.Owner.ToString())).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#owner"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("Власник", factory);
                column.Resizable = true;
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnOwnerType">
        <xsl:param name="RowType" />
            //OwnerType
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.Child = LabelTablePartCell.New();
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is LabelTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["#owner_type"] = ()=&gt; cell.SetText(row.OwnerType)).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#owner_type"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("Тип власника", factory);
                column.Resizable = true;
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnOwnerName">
        <xsl:param name="RowType" />
            //OwnerName
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.Child = LabelTablePartCell.New();
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is LabelTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["#owner_name"] = ()=&gt; cell.SetText(row.OwnerName)).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#owner_name"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("Назва власника", factory);
                column.Resizable = true;
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnOwnerLineNum">
        <xsl:param name="RowType" />
            //OwnerLineNum
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.Child = LabelTablePartCell.New();
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is LabelTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["#owner_line_num"] = ()=&gt; cell.SetText(row.OwnerLineNum.ToString())).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#owner_line_num"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("№", factory);
                column.Resizable = true;
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <xsl:template name="AddColumnLabel">
    <xsl:param name="ConfTypeName" />
    <xsl:param name="RowType" />
    <xsl:param name="Fields" />
        <xsl:for-each select="$Fields">
            //Назва: <xsl:value-of select="Name"/>, "<xsl:value-of select="Caption"/>"
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.Child = LabelTablePartCell.NewFromType("<xsl:value-of select="Type"/>");
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Child is LabelTablePartCell cell &amp;&amp; listItem.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["<xsl:value-of select="Name"/>"] = ()=&gt; cell.SetText(row.Fields["<xsl:value-of select="Name"/>"])).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["<xsl:value-of select="Name"/>"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("<xsl:value-of select="Caption"/>", factory);
                column.Resizable = true;
                <xsl:if test="Size != '0'">column.FixedWidth = <xsl:value-of select="Size"/>;</xsl:if>
                form.Grid.AppendColumn(column);
            }
        </xsl:for-each>
  </xsl:template>

  <xsl:template name="AddColumnLabelTree">
    <xsl:param name="ConfTypeName" />
    <xsl:param name="RowType" />
    <xsl:param name="Fields" />
        <xsl:for-each select="$Fields">
            //Назва: <xsl:value-of select="Name"/>, "<xsl:value-of select="Caption"/>"
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    listItem.Child = LabelTablePartCell.NewFromType("<xsl:value-of select="Type"/>");
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.GetItem() is TreeListRow treeRow &amp;&amp; listItem.Child is LabelTablePartCell cell &amp;&amp; treeRow.Item is <xsl:value-of select="$RowType"/> row)
                        (row.Update["<xsl:value-of select="Name"/>"] = ()=&gt; cell.SetText(row.Fields["<xsl:value-of select="Name"/>"])).Invoke();
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.GetItem() is TreeListRow treeRow &amp;&amp; treeRow.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["<xsl:value-of select="Name"/>"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("<xsl:value-of select="Caption"/>", factory);
                column.Resizable = true;
                <xsl:if test="Size != '0'">column.FixedWidth = <xsl:value-of select="Size"/>;</xsl:if>
                form.Grid.AppendColumn(column);
            }
        </xsl:for-each>
  </xsl:template>

  <xsl:template name="AddColumnTreeExpander">
    <xsl:param name="RowType" />
    <xsl:param name="Field" />
        <xsl:if test="$Field">
            //TreeExpander+Image+Label
            {
                SignalListItemFactory factory = SignalListItemFactory.New();
                factory.OnSetup += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    TreeExpander expander = TreeExpander.New();
                    expander.SetChild(ImageLabelTablePartCell.New());
                    listItem.SetChild(expander);
                };
                factory.OnBind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.GetChild() is TreeExpander expander &amp;&amp; listItem.GetItem() is TreeListRow treeRow)
                    {
                        expander.SetListRow(treeRow);
                        if (expander.GetChild() is ImageLabelTablePartCell cell &amp;&amp; treeRow.Item is <xsl:value-of select="$RowType"/> row &amp;&amp; !row.UniqueID.IsEmpty()) <!-- Для пустого рядка (InsertEmptyFirstRow) не виводиться іконка -->
                            (row.Update["#tree+image+label"] = ()=&gt; { <!-- Назва поля починається з #, так як це службове поле. Реальне поле не може так називатися -->
                                if (row.IsLoading)
                                    cell.SetSpinner();
                                else
                                    cell.SetImageAndText(row.IsFolder? 
                                        (row.DeletionLabel ? InterfaceGtk4.Icon.ForTree.Delete : InterfaceGtk4.Icon.ForTree.Normal) : 
                                        (row.DeletionLabel ? InterfaceGtk4.Icon.ForTabularLists.Delete : InterfaceGtk4.Icon.ForTabularLists.Normal), row.Fields["<xsl:value-of select="$Field/Name"/>"]);
                            }).Invoke();
                    }
                };
                factory.OnUnbind += (_, args) =&gt;
                {
                    if (args.Object is not ListItem listItem) return;
                    if (listItem.GetChild() is TreeExpander expander) expander.SetListRow(null);
                    if (listItem.GetItem() is TreeListRow treeRow &amp;&amp; treeRow.Item is <xsl:value-of select="$RowType"/> row)
                        row.Update["#tree+image+label"] = null;
                };
                ColumnViewColumn column = ColumnViewColumn.New("<xsl:value-of select="$Field/Caption"/>", factory);
                column.Resizable = true;
                <xsl:if test="$Field/Size != '0'">column.FixedWidth = <xsl:value-of select="$Field/Size"/>;</xsl:if>
                form.Grid.AppendColumn(column);
            }
        </xsl:if>
  </xsl:template>

  <xsl:template name="AddColumnEmpty">
            { /* Пуста колонка для заповнення вільного простору */
                ColumnViewColumn column = ColumnViewColumn.New(null, null);
                column.Resizable = true;
                column.Expand = true;
                form.Grid.AppendColumn(column);
            }
  </xsl:template>

  <!-- Вибірка -->
  <xsl:template name="Select">
    <xsl:param name="ConfTypeGroup" />
    <xsl:param name="ConfTypeName" />
    <xsl:param name="SelectType" />
    <!-- Для ієрархії довідника-->
    <xsl:param name="DirectoryType" />
    <xsl:param name="ParentField" />
    <xsl:param name="DirectoryAllowedContent" />
    <xsl:param name="DirectoryIsFolderField" />

            <xsl:value-of select="$ConfTypeGroup"/>.<xsl:value-of select="$ConfTypeName"/>_<xsl:value-of select="$SelectType"/><xsl:text> </xsl:text><xsl:value-of select="$ConfTypeName"/>_Select = new();
            <xsl:if test="$ConfTypeGroup = 'Довідники' or $ConfTypeGroup = 'Документи'"><!-- Для довідників та документів -->
                <xsl:value-of select="$ConfTypeName"/>_Select.QuerySelect.Field.AddRange(
                [
                    <xsl:text>"deletion_label"</xsl:text>,
                    <!-- Для ієрархічних довідників -->
                    <xsl:if test="$ConfTypeGroup = 'Довідники' and $DirectoryType = 'Hierarchical'">
                        <!-- 
                            Родич, додаткове поле parent. 
                            Це поле потрібне для динамічного підвантаження, щоб розділити підвантажені елементи за полем Родич. 
                            Це поле не повинно конфліктувати якщо воно буде включене в табличний список, 
                            так як його тип pointer і воно додається в таблицю через join
                        -->
                        <xsl:if test="normalize-space($ParentField) != ''">
                            <xsl:text>/* + parent */ </xsl:text>
                            <xsl:value-of select="concat($ConfTypeGroup, '.', $ConfTypeName, '_Const.', $ParentField)"/>,
                        </xsl:if>
                        <!-- Тип контенту папки та елементи, додаткове поле isfolders -->
                        <xsl:if test="$DirectoryAllowedContent = 'FoldersAndElements'">
                            <xsl:text>/* + isfolders */ </xsl:text>
                            <xsl:value-of select="concat($ConfTypeGroup, '.', $ConfTypeName, '_Const.', $DirectoryIsFolderField)"/>,
                        </xsl:if>
                    </xsl:if>
                    <xsl:if test="$ConfTypeGroup = 'Документи'"><!-- Для документів додаткове поле spend -->
                        <xsl:text>/* + spend */ "spend"</xsl:text>,
                    </xsl:if>
                    <xsl:for-each select="Fields/Field[Type != 'pointer']">
                        <xsl:text>/*</xsl:text><xsl:value-of select="Name"/><xsl:text>*/ </xsl:text>
                        <xsl:value-of select="concat($ConfTypeGroup, '.', $ConfTypeName, '_Const.', Name)"/>,
                    </xsl:for-each>
                ]);
            </xsl:if>

            <!-- Добавлення Sql функції для полів тип яких date -->
            <xsl:for-each select="Fields/Field[Type = 'date']">
                /* Форматування дати */
                <xsl:value-of select="$ConfTypeName"/>_Select.QuerySelect.SqlFunc.Add(new SqlFunc(<xsl:value-of select="$ConfTypeGroup"/>.<xsl:value-of select="$ConfTypeName"/>_Const.<xsl:value-of select="Name"/>, "TO_CHAR", ["'dd.mm.yyyy'"]));
            </xsl:for-each>

            <xsl:if test="$ConfTypeGroup = 'Довідники' or $ConfTypeGroup = 'Документи'"><!-- Для довідників та документів -->
                <!-- Сортування -->
                <xsl:for-each select="Fields/Field[SortField = 'True']">
                    /* Сортування */
                    <xsl:variable name="SortDirection">
                        <xsl:choose>
                            <xsl:when test="SortDirection = 'True'">SelectOrder.DESC</xsl:when>
                            <xsl:otherwise>SelectOrder.ASC</xsl:otherwise>
                        </xsl:choose>
                    </xsl:variable>
                    <xsl:value-of select="$ConfTypeName"/>_Select.QuerySelect.Order.Add(<xsl:choose>
                        <xsl:when test="Type = 'pointer'">"<xsl:value-of select="Name"/>"</xsl:when>
                        <xsl:otherwise> <xsl:value-of select="$ConfTypeGroup"/>.<xsl:value-of select="$ConfTypeName"/>_Const.<xsl:value-of select="Name"/></xsl:otherwise>
                    </xsl:choose>
                    <xsl:text>, </xsl:text><xsl:value-of select="$SortDirection"/>);
                </xsl:for-each>

                <!-- Приєднання таблиць -->
                <xsl:for-each select="Fields/Field[Type = 'pointer' or Type = 'composite_pointer']">
                    <xsl:choose>
                        <xsl:when test="Type = 'pointer'">
                            /* Приєднання pointer */
                            <xsl:value-of select="substring-before(Pointer, '.')"/>.<xsl:value-of select="substring-after(Pointer, '.')"/>_Pointer.GetJoin(<xsl:value-of select="$ConfTypeName"/>_Select.QuerySelect, <xsl:value-of select="$ConfTypeGroup"/>.<xsl:value-of select="$ConfTypeName"/>_Const.<xsl:value-of select="Name"/>,
                            <xsl:value-of select="$ConfTypeName"/>_Select.QuerySelect.Table, "join_tab_<xsl:value-of select="position()"/>", "<xsl:value-of select="Name"/>");
                        </xsl:when>
                        <xsl:when test="Type = 'composite_pointer'">
                            /* Приєднання composite_pointer */
                            <xsl:value-of select="$ConfTypeName"/>_Select.QuerySelect.FieldAndAlias.Add(new ValueName&lt;string&gt;($"{SpecialFunc.CompositePresentation}({<xsl:value-of select="$ConfTypeGroup"/>.<xsl:value-of select="$ConfTypeName"/>_Const.<xsl:value-of select="Name"/>})", "<xsl:value-of select="Name"/>"));
                        </xsl:when>
                    </xsl:choose>
                </xsl:for-each>
            </xsl:if>

            <xsl:if test="$ConfTypeGroup = 'РегістриНакопичення' or $ConfTypeGroup = 'РегістриВідомостей'"><!-- Для регістрів -->
                /* Приєднання */
                <xsl:value-of select="$ConfTypeName"/>_Select.FillJoin(["period", "owner"<xsl:if test="$ConfTypeGroup = 'РегістриНакопичення'">, "ownerlinenum"</xsl:if>]);
            </xsl:if>

            <!-- Додаткові поля -->
            <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                /* Додаткове поле: <xsl:value-of select="Name"/> */
                <xsl:value-of select="$ConfTypeName"/>_Select.QuerySelect.FieldAndAlias.Add(new ValueName&lt;string&gt;(@$"(<xsl:value-of select="normalize-space(Value)"/>)", "<xsl:value-of select="Name"/>"));
            </xsl:for-each>
  </xsl:template>

  <xsl:template match="/">
/*
 *
 * Конфігурації "<xsl:value-of select="Configuration/Name"/>"
 * Автор <xsl:value-of select="Configuration/Author"/>
 * Дата конфігурації: <xsl:value-of select="Configuration/DateTimeSave"/>
 *
 *
 * Цей код згенерований в Конфігураторі 3. Шаблон Gtk4.xslt
 *
 */

using Gtk;
using GObject;
using InterfaceGtk4;
using AccountingSoftware;
using <xsl:value-of select="Configuration/NameSpaceGeneratedCode"/>.Перелічення;
using <xsl:value-of select="Configuration/NameSpace"/>;

namespace <xsl:value-of select="Configuration/NameSpaceGeneratedCode"/>.Довідники.ТабличніСписки
{
    <xsl:for-each select="Configuration/Directories/Directory">
      <xsl:variable name="DirectoryName" select="Name"/>
      <!-- Для ієрархії -->
      <xsl:variable name="DirectoryType" select="Type"/>
      <xsl:variable name="ParentField" select="ParentField"/> <!-- Поле Родич (тільки для ієрархічного) -->
      <xsl:variable name="DirectoryAllowedContent" select="AllowedContent"/>
      <xsl:variable name="DirectoryIsFolderField" select="IsFolderField"/>
      <!-- Підпорядкування довідника -->
      <xsl:variable name="DirectoryOwner" select="DirectoryOwner"/>
      <xsl:variable name="SelectType">Select</xsl:variable>
      <xsl:variable name="RowType">
          <xsl:choose>
              <xsl:when test="$DirectoryType = 'Hierarchical'">DirectoryHierarchicalRow</xsl:when>
              <xsl:otherwise>DirectoryRowJournal</xsl:otherwise>
          </xsl:choose>
      </xsl:variable>
      <!-- Для функцій -->
      <xsl:variable name="FieldsFilter" select="Fields/Field[Type = 'string' or Type = 'integer' or Type = 'numeric' or Type = 'date' or Type = 'datetime' or Type = 'time']"/> <!-- Відфільтровані поля по типу даних -->
      <xsl:variable name="DirectoryOwnerPointer"><xsl:if test="normalize-space($DirectoryOwner) != ''"><xsl:value-of select="substring-after($DirectoryOwner, '.')"/></xsl:if></xsl:variable>
    #region DIRECTORY "<xsl:value-of select="$DirectoryName"/>"
    <xsl:if test="1=0"><!-- Відключено наразі -->
    public static class <xsl:value-of select="$DirectoryName"/>_Function
    {
        public static List&lt;Where&gt; WhereClause(string searchText)  =&gt; [
            <xsl:choose>
                <xsl:when test="$FieldsFilter[IsSearch = '1']">
                    <xsl:for-each select="$FieldsFilter[IsSearch = '1']">
            //<xsl:value-of select="Name"/>
            new Where(<xsl:if test="position() != 1">Comparison.OR, </xsl:if><xsl:value-of select="$DirectoryName"/>_Const.<xsl:value-of select="Name"/>, Comparison.LIKE, searchText) { <xsl:call-template name="Function_FuncToField" /> },
                    </xsl:for-each>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:if test="$FieldsFilter[Name = 'Код']">
            //Код
            new Where(<xsl:value-of select="$DirectoryName"/>_Const.Код, Comparison.LIKE, searchText) { FuncToField = "LOWER" },
                    </xsl:if>
                    <xsl:if test="$FieldsFilter[Name = 'Назва']">
            //Назва
            new Where(<xsl:if test="$FieldsFilter[Name = 'Код']">Comparison.OR, </xsl:if><xsl:value-of select="$DirectoryName"/>_Const.Назва, Comparison.LIKE, searchText) { FuncToField = "LOWER" },
                    </xsl:if>
                </xsl:otherwise>
            </xsl:choose>
        ];

        public static async Task OpenPageElement(bool IsNew, UniqueID? uniqueID = null, Action&lt;UniqueID?&gt;? сallBack_LoadRecords = null, Action&lt;UniqueID&gt;? сallBack_OnSelectPointer = null<xsl:if test="normalize-space($DirectoryOwner) != ''">, <xsl:value-of select="$DirectoryOwnerPointer"/>_Pointer? Власник = null</xsl:if>)
        {
            <xsl:value-of select="$DirectoryName"/>_Елемент page = <xsl:value-of select="$DirectoryName"/>_Елемент.New();
            page.CallBack_LoadRecords = сallBack_LoadRecords;
            page.CallBack_OnSelectPointer = сallBack_OnSelectPointer;

            if (IsNew)
            {
                await page.Елемент.New();
                <xsl:if test="normalize-space($DirectoryOwner) != ''">
                    if (Власник != null) page.ВласникДляНового = Власник;
                </xsl:if>
            }
            else if (uniqueID == null || !await page.Елемент.Read(uniqueID))
            {
                await Message.Info(Program.BasicForm, "Не вдалось прочитати!");
                return;
            }

            Program.BasicForm?.NotebookFunc.CreatePage(page.Caption, page);
            await page.SetValue();
        }

        public static async Task OpenPageList(UniqueID? uniqueID = null, ConfigurationDirectories.HierarchicalContentType? allowedContentSelection = null, UniqueID? openFolder = null, Action&lt;UniqueID&gt;? сallBack_OnSelectPointer = null<xsl:if test="normalize-space($DirectoryOwner) != ''">, <xsl:value-of select="$DirectoryOwnerPointer"/>_Pointer? Власник = null</xsl:if>)
        {
            <xsl:value-of select="$DirectoryName"/>_Список page = <xsl:value-of select="$DirectoryName"/>_Список.New();
            page.AllowedContentSelection  = allowedContentSelection;
            page.OpenFolder = openFolder;
            page.DirectoryPointerItem = uniqueID;
            page.CallBack_OnSelectPointer = сallBack_OnSelectPointer;
            <xsl:if test="normalize-space($DirectoryOwner) != ''">
                if (Власник != null) page.Власник.Pointer = Власник;
            </xsl:if>
            Program.BasicForm?.NotebookFunc.CreatePage(<xsl:value-of select="$DirectoryName"/>_Const.FULLNAME, page);
            await page.SetValue();
        }

        public static async Task SetDeletionLabel(UniqueID uniqueID)
        {
            <xsl:value-of select="$DirectoryName"/>_Pointer Вказівник = new(uniqueID);
            bool? label = await Вказівник.GetDeletionLabel();
            if (label.HasValue) await Вказівник.SetDeletionLabel(!label.Value);
        }

        public static async Task&lt;UniqueID?&gt; Copy(UniqueID uniqueID)
        {
            <xsl:value-of select="$DirectoryName"/>_Object Обєкт = new();
            if (await Обєкт.Read(uniqueID))
            {
                <xsl:value-of select="$DirectoryName"/>_Object Новий = await Обєкт.Copy(true);
                await Новий.Save();
                <xsl:for-each select="TabularParts/TablePart">
                    await Новий.<xsl:value-of select="Name"/>_TablePart.Save(false); // Таблична частина "<xsl:value-of select="Name"/>"
                </xsl:for-each>
                return Новий.UniqueID;
            }
            else
            {
                await Message.Info(Program.BasicForm, "Не вдалось прочитати!");
                return null;
            }
        }
    }
    </xsl:if>
        <xsl:for-each select="TabularLists/TabularList">
            <xsl:variable name="TabularListName" select="Name"/>
    public static class <xsl:value-of select="$DirectoryName"/>_<xsl:value-of select="$TabularListName"/>
    {
        <xsl:if test="$DirectoryType = 'Hierarchical'">
        /* Тип вмісту довідника (елемент, папки, чи папки та елементи) */
        static readonly ConfigurationDirectories.HierarchicalContentType AllowedContent = Configuration.GetAllowedContent("<xsl:value-of select="$DirectoryAllowedContent"/>");
        </xsl:if>
        public static void AddColumn(DirectoryFormJournalBase form)
        { 
            <xsl:choose>
                <xsl:when test="$DirectoryType = 'Hierarchical'">
                    <xsl:call-template name="AddColumnTreeExpander">
                        <xsl:with-param name="RowType" select="$RowType"/>
                        <xsl:with-param name="Field" select="Fields/Field[position() = 1]" />
                    </xsl:call-template>

                    <xsl:call-template name="AddColumnLabelTree">
                        <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
                        <xsl:with-param name="RowType" select="$RowType"/>
                        <xsl:with-param name="Fields" select="Fields/Field[position() &gt; 1]" />
                    </xsl:call-template>

                    <xsl:call-template name="AddColumnLabelTree">
                        <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
                        <xsl:with-param name="RowType" select="$RowType"/>
                        <xsl:with-param name="Fields" select="Fields/AdditionalField[Visible = 'True']" />
                    </xsl:call-template>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:call-template name="AddColumnImageLabel">
                        <xsl:with-param name="RowType" select="$RowType"/>
                        <xsl:with-param name="Field" select="Fields/Field[position() = 1]" />
                    </xsl:call-template>

                    <xsl:call-template name="AddColumnLabel">
                        <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
                        <xsl:with-param name="RowType" select="$RowType"/>
                        <xsl:with-param name="Fields" select="Fields/Field[position() &gt; 1]" />
                    </xsl:call-template>

                    <xsl:call-template name="AddColumnLabel">
                        <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
                        <xsl:with-param name="RowType" select="$RowType"/>
                        <xsl:with-param name="Fields" select="Fields/AdditionalField[Visible = 'True']" />
                    </xsl:call-template>
                </xsl:otherwise>
            </xsl:choose>

            <xsl:call-template name="AddColumnEmpty" />
        }

        public static void CreateFilter(DirectoryFormJournalBase form)
        {
            <xsl:call-template name="CreateFilter">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
            </xsl:call-template>
        }

        public static async Task UpdateRecords(DirectoryFormJournalBase form)
        {
            List&lt;ObjectChanged&gt; records = [];
            lock (form.Loсked)
            {
                while(form.RecordsChangedQueue.Count &gt; 0) //Видобуваю все із черги
                    records.AddRange(form.RecordsChangedQueue.Dequeue());
            }

            if (records.Count == 0) return;

            //Словник для швидкого пошуку
            Dictionary&lt;Guid, <xsl:value-of select="$RowType"/>&gt; storeMap = [];
            MultiSelection model = (MultiSelection)form.Grid.Model;
            for (uint i = 0; i &lt; model.GetNItems(); i++)
            {<xsl:choose>
                <xsl:when test="$DirectoryType = 'Hierarchical'">
                if (model.GetObject(i) is TreeListRow row &amp;&amp; row.GetItem() is <xsl:value-of select="$RowType"/> item)
                    storeMap.TryAdd(item.UniqueID.UGuid, item);
                </xsl:when>
                <xsl:otherwise>
                if (model.GetObject(i) is <xsl:value-of select="$RowType"/> item) 
                    storeMap.TryAdd(item.UniqueID.UGuid, item);
                </xsl:otherwise>
            </xsl:choose>}
            
            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">Довідники</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
                <xsl:with-param name="SelectType">Select</xsl:with-param>

                <xsl:with-param name="DirectoryType"><xsl:value-of select="$DirectoryType"/></xsl:with-param>
                <xsl:with-param name="DirectoryAllowedContent"><xsl:value-of select="$DirectoryAllowedContent"/></xsl:with-param>
                <xsl:with-param name="DirectoryIsFolderField"><xsl:value-of select="$DirectoryIsFolderField"/></xsl:with-param>
            </xsl:call-template>

            /* Відбори */
            <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.Add(new Where("uid", Comparison.IN, "'" + string.Join("', '", records.Select(x =&gt; x.Uid)) + "'", true));

            <!-- Вибрати дані -->
            await <xsl:value-of select="$DirectoryName"/>_Select.Select();
            while (<xsl:value-of select="$DirectoryName"/>_Select.MoveNext())
            {
                Довідники.<xsl:value-of select="$DirectoryName"/>_Pointer? curr = <xsl:value-of select="$DirectoryName"/>_Select.Current;
                if (curr != null)
                {
                    Dictionary&lt;string, object&gt; Fields = curr.Fields;
                    <xsl:value-of select="$RowType"/> row = <xsl:value-of select="$RowType"/>.New();
                    row.UniqueID = curr.UniqueID;
                    row.DeletionLabel = (bool)Fields["deletion_label"];
                    <xsl:for-each select="Fields/Field">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValue"><xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param></xsl:call-template>);
                    </xsl:for-each>
                    <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", Fields["<xsl:value-of select="Name"/>"].ToString());
                    </xsl:for-each>
                    <xsl:if test="$DirectoryType = 'Hierarchical'">
                        row.AllowedContent = AllowedContent;
                        <xsl:if test="$DirectoryAllowedContent = 'FoldersAndElements'">
                            row.IsFolder = (bool)Fields[Довідники.<xsl:value-of select="concat($DirectoryName, '_Const.', $DirectoryIsFolderField)"/>];
                        </xsl:if>
                    </xsl:if>
                    if (storeMap.TryGetValue(curr.UniqueID.UGuid, out <xsl:value-of select="$RowType"/>? rowUp))
                    {
                        rowUp.DeletionLabel = row.DeletionLabel;
                        rowUp.Fields = row.Fields;
                        rowUp.OnUpdate();
                    }
                    else if (records.Find(x =&gt; x.Uid.Equals(curr.UniqueID.UGuid))?.Type == TypeObjectChanged.Add)
                        form.Store.Append(row);
                }
            }
        }

        <xsl:if test="$DirectoryType = 'Hierarchical'">
        public static DirectoryHierarchicalRow LoadEmptyChildren(DirectoryFormJournalBase form)
        {
            <xsl:value-of select="$RowType"/> row = <xsl:value-of select="$RowType"/>.New();
            <xsl:for-each select="Fields/Field">
                <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", null);
            </xsl:for-each>
            <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", null);
            </xsl:for-each>
            row.AllowedContent = AllowedContent;
            return row;
        }

        public static async Task&lt;List&lt;DirectoryHierarchicalRow&gt;&gt; LoadChildren(DirectoryFormJournalBase form, UniqueID[] parents)
        {
            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">Довідники</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
                <xsl:with-param name="SelectType"><xsl:value-of select="$SelectType"/></xsl:with-param>

                <xsl:with-param name="DirectoryType"><xsl:value-of select="$DirectoryType"/></xsl:with-param>
                <xsl:with-param name="ParentField"><xsl:value-of select="$ParentField"/></xsl:with-param>
                <xsl:with-param name="DirectoryAllowedContent"><xsl:value-of select="$DirectoryAllowedContent"/></xsl:with-param>
                <xsl:with-param name="DirectoryIsFolderField"><xsl:value-of select="$DirectoryIsFolderField"/></xsl:with-param>
            </xsl:call-template>

            /* Відбір по полю Родич */
            <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.Add(new(Довідники.<xsl:value-of select="$DirectoryName"/>_Const.<xsl:value-of select="$ParentField"/>, Comparison.IN, $"'{string.Join("', '", parents.Select(x =&gt; x.UGuid))}'", true));

            /* Сховати відкриту папку для вибору */
            if (form.OpenFolder != null)
                <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.Add(new("uid", Comparison.NOT, form.OpenFolder.UGuid));
            
            <!-- Вибрати дані -->
            await <xsl:value-of select="$DirectoryName"/>_Select.Select();
            List&lt;DirectoryHierarchicalRow&gt; list = new(<xsl:value-of select="$DirectoryName"/>_Select.Count());
            while (<xsl:value-of select="$DirectoryName"/>_Select.MoveNext())
            {
                Довідники.<xsl:value-of select="$DirectoryName"/>_Pointer? curr = <xsl:value-of select="$DirectoryName"/>_Select.Current;
                if (curr != null)
                {
                    Dictionary&lt;string, object&gt; Fields = curr.Fields;
                    <xsl:value-of select="$RowType"/> row = <xsl:value-of select="$RowType"/>.New();
                    row.UniqueID = curr.UniqueID;
                    row.DeletionLabel = (bool)Fields["deletion_label"];
                    row.Parent = new UniqueID(Fields[Довідники.<xsl:value-of select="concat($DirectoryName, '_Const.', $ParentField)"/>]);
                    <xsl:for-each select="Fields/Field">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValue"><xsl:with-param name="ConfTypeName">Довідники.<xsl:value-of select="$DirectoryName"/></xsl:with-param></xsl:call-template>);
                    </xsl:for-each>
                    <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", Fields["<xsl:value-of select="Name"/>"].ToString() ?? "");
                    </xsl:for-each>
                    row.AllowedContent = AllowedContent;
                    <xsl:if test="$DirectoryAllowedContent = 'FoldersAndElements'">
                    row.IsFolder = (bool)Fields[Довідники.<xsl:value-of select="concat($DirectoryName, '_Const.', $DirectoryIsFolderField)"/>];
                    </xsl:if>
                    list.Add(row);
                }
            }

            return list;
        }
        </xsl:if>

        public static async Task LoadRecords(DirectoryFormJournalBase form)
        {
            form.BeforeLoadRecords();

            //Вибраний елемент
            UniqueID? unigueIDSelect = form.SelectPointerItem ?? form.DirectoryPointerItem;

            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">Довідники</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DirectoryName"/></xsl:with-param>
                <xsl:with-param name="SelectType"><xsl:value-of select="$SelectType"/></xsl:with-param>

                <xsl:with-param name="DirectoryType"><xsl:value-of select="$DirectoryType"/></xsl:with-param>
                <xsl:with-param name="DirectoryAllowedContent"><xsl:value-of select="$DirectoryAllowedContent"/></xsl:with-param>
                <xsl:with-param name="DirectoryIsFolderField"><xsl:value-of select="$DirectoryIsFolderField"/></xsl:with-param>
            </xsl:call-template>

            /* Відбори */
            if (form.WhereList != null) <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.AddRange(form.WhereList);

            /* Додатковий відбір Parent */
            if (form.ParentWhereList != null &amp;&amp; !form.IsUseHierarchy() &amp;&amp; form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Standart)
                <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.AddRange(form.ParentWhereList);

            <xsl:if test="normalize-space($DirectoryOwner) != ''">
            /* Додатковий відбір Owner */
            if (form.OwnerWhereListFunc != null &amp;&amp; form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Standart)
                <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.AddRange(form.OwnerWhereListFunc.Invoke());
            </xsl:if>

            <xsl:choose>
                <xsl:when test="$DirectoryType = 'Hierarchical'">
            /* Сховати відкриту папку для вибору */
            if (form.OpenFolder != null)
                <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.Add(new("uid", Comparison.NOT, form.OpenFolder.UGuid));

            /* Тільки елементи верхнього рівня для стандартного виводу */
            if (form.WhereList == null &amp;&amp; form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Standart)
                <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect.Where.AddRange([
                    new(Довідники.<xsl:value-of select="$DirectoryName"/>_Const.<xsl:value-of select="$ParentField"/>, Comparison.EQ, Guid.Empty) { Group = "_topLevel" },
                    new(Comparison.OR, Довідники.<xsl:value-of select="$DirectoryName"/>_Const.<xsl:value-of select="$ParentField"/>, Comparison.ISNULL, null, true) { Group = "_topLevel" }
                ]);
                </xsl:when>
                <xsl:otherwise>
            /* Cторінки */
            await form.SplitPages(<xsl:value-of select="$DirectoryName"/>_Select.SplitSelectToPages, <xsl:value-of select="$DirectoryName"/>_Select.QuerySelect, unigueIDSelect);
            uint selectPosition = 0;
                </xsl:otherwise>
            </xsl:choose>

            <!-- Вибрати дані -->
            await <xsl:value-of select="$DirectoryName"/>_Select.Select();
            List&lt;<xsl:value-of select="$RowType"/>&gt; rows = new(<xsl:value-of select="$DirectoryName"/>_Select.Count());

            <xsl:if test="$DirectoryType = 'Hierarchical'">
            /* Пустий рядок */
            if (form.InsertEmptyFirstRow) rows.Add(LoadEmptyChildren(form));
            </xsl:if>

            while (<xsl:value-of select="$DirectoryName"/>_Select.MoveNext())
            {
                Довідники.<xsl:value-of select="$DirectoryName"/>_Pointer? curr = <xsl:value-of select="$DirectoryName"/>_Select.Current;
                if (curr != null)
                {
                    Dictionary&lt;string, object&gt; Fields = curr.Fields;
                    <xsl:value-of select="$RowType"/> row = <xsl:value-of select="$RowType"/>.New();
                    row.UniqueID = curr.UniqueID;
                    row.DeletionLabel = (bool)Fields["deletion_label"];
                    <xsl:for-each select="Fields/Field">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValue"><xsl:with-param name="ConfTypeName">Довідники.<xsl:value-of select="$DirectoryName"/></xsl:with-param></xsl:call-template>);
                    </xsl:for-each>
                    <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", Fields["<xsl:value-of select="Name"/>"].ToString() ?? "");
                    </xsl:for-each>
                    <xsl:choose>
                        <xsl:when test="$DirectoryType = 'Hierarchical'">
                    row.AllowedContent = AllowedContent;
                    <xsl:if test="$DirectoryAllowedContent = 'FoldersAndElements'">
                    row.IsFolder = (bool)Fields[Довідники.<xsl:value-of select="concat($DirectoryName, '_Const.', $DirectoryIsFolderField)"/>];
                    </xsl:if>
                    rows.Add(row);
                        </xsl:when>
                        <xsl:otherwise>
                    rows.Add(row);
                    if (selectPosition == 0 &amp;&amp; row.UniqueID.Equals(unigueIDSelect)) selectPosition = (uint)rows.Count;
                        </xsl:otherwise>
                    </xsl:choose>
                }
            }
            form.Store.Splice(0, form.Store.GetNItems(), [.. rows], (uint)rows.Count);
            <xsl:choose>
                <xsl:when test="$DirectoryType = 'Hierarchical'">
            /* Вибірка всіх родичів для вибраного елементу */
            List&lt;UniqueID&gt; parents = [];
            if (unigueIDSelect != null &amp;&amp; !unigueIDSelect.IsEmpty())
            {
                <xsl:value-of select="$DirectoryName"/>_SelectHierarchical selectParents = new();
                selectParents.QuerySelect.ParentUid = unigueIDSelect;
                selectParents.QuerySelect.Reverse = true;
                await selectParents.Select();
                while (selectParents.MoveNext())
                {
                    Довідники.<xsl:value-of select="$DirectoryName"/>_Pointer? curr = selectParents.Current;
                    if (curr != null) parents.Add(curr.UniqueID);
                }                        
                parents.Reverse();
            }
            await form.AfterLoadRecords(parents, unigueIDSelect);
                </xsl:when>
                <xsl:otherwise>
            form.AfterLoadRecords(selectPosition);
                </xsl:otherwise>
            </xsl:choose>
        }
    }
        </xsl:for-each>
    #endregion
    </xsl:for-each>
}

namespace <xsl:value-of select="Configuration/NameSpaceGeneratedCode"/>.Документи.ТабличніСписки
{
    <xsl:for-each select="Configuration/Documents/Document">
      <xsl:variable name="DocumentName" select="Name"/>
      <xsl:variable name="SelectType">Select</xsl:variable>
    #region DOCUMENT "<xsl:value-of select="$DocumentName"/>"
        <xsl:for-each select="TabularLists/TabularList">
            <xsl:variable name="TabularListName" select="Name"/>
    public static class <xsl:value-of select="$DocumentName"/>_<xsl:value-of select="$TabularListName"/>
    {
        public static void AddColumn(DocumentFormJournalBase form)
        {
            <xsl:call-template name="AddColumnSpend" />

            <xsl:call-template name="AddColumnImageLabel">
                <xsl:with-param name="RowType">DocumentRowJournal</xsl:with-param>
                <xsl:with-param name="Field" select="Fields/Field[position() = 1]" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DocumentName"/></xsl:with-param>
                <xsl:with-param name="RowType">DocumentRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/Field[position() &gt; 1]" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DocumentName"/></xsl:with-param>
                <xsl:with-param name="RowType">DocumentRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/AdditionalField[Visible = 'True']" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnEmpty" />
        }

        public static void CreateFilter(DocumentFormJournalBase form)
        {
            <xsl:call-template name="CreateFilter">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DocumentName"/></xsl:with-param>
            </xsl:call-template>
        }

        public static async Task UpdateRecords(DocumentFormJournalBase form)
        {
            List&lt;ObjectChanged&gt; records = [];
            lock (form.Loсked)
            {
                while(form.RecordsChangedQueue.Count &gt; 0)
                    records.AddRange(form.RecordsChangedQueue.Dequeue());
            }

            if (records.Count == 0) return;

            //Словник для швидкого пошуку
            Dictionary&lt;Guid, DocumentRowJournal&gt; storeMap = [];
            for (uint i = 0; i &lt; form.Store.GetNItems(); i++)
                if (form.Store.GetObject(i) is DocumentRowJournal item) storeMap.TryAdd(item.UniqueID.UGuid, item);
            
            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">Документи</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DocumentName"/></xsl:with-param>
                <xsl:with-param name="SelectType"><xsl:value-of select="$SelectType"/></xsl:with-param>
            </xsl:call-template>

            /* Відбори */
            <xsl:value-of select="$DocumentName"/>_Select.QuerySelect.Where.Add(new Where("uid", Comparison.IN, "'" + string.Join("', '", records.Select(x =&gt; x.Uid)) + "'", true));

            <!-- Вибрати дані -->
            await <xsl:value-of select="$DocumentName"/>_Select.Select();
            while (<xsl:value-of select="$DocumentName"/>_Select.MoveNext())
            {
                Документи.<xsl:value-of select="$DocumentName"/>_Pointer? curr = <xsl:value-of select="$DocumentName"/>_Select.Current;
                if (curr != null)
                {
                    Dictionary&lt;string, object&gt; Fields = curr.Fields;
                    DocumentRowJournal row = DocumentRowJournal.New();
                    row.UniqueID = curr.UniqueID;
                    row.DeletionLabel = (bool)Fields["deletion_label"];
                    row.Spend = (bool)Fields["spend"];
                    <xsl:for-each select="Fields/Field">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValue"><xsl:with-param name="ConfTypeName"><xsl:value-of select="$DocumentName"/></xsl:with-param></xsl:call-template>);
                    </xsl:for-each>
                    <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", Fields["<xsl:value-of select="Name"/>"].ToString() ?? "");
                    </xsl:for-each>
                    if (storeMap.TryGetValue(curr.UniqueID.UGuid, out DocumentRowJournal? rowUp))
                    {
                        rowUp.DeletionLabel = row.DeletionLabel;
                        rowUp.Spend = row.Spend;
                        rowUp.Fields = row.Fields;
                        rowUp.OnUpdate();
                    }
                    else if (records.Find(x =&gt; x.Uid.Equals(curr.UniqueID.UGuid))?.Type == TypeObjectChanged.Add)
                        form.Store.Append(row);
                }
            }
        }

        public static async Task LoadRecords(DocumentFormJournalBase form)
        {
            form.BeforeLoadRecords();
            UniqueID? unigueIDSelect = form.SelectPointerItem ?? form.DocumentPointerItem;

            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">Документи</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$DocumentName"/></xsl:with-param>
                <xsl:with-param name="SelectType"><xsl:value-of select="$SelectType"/></xsl:with-param>
            </xsl:call-template>

            /* Відбори */
            if (form.WhereList != null) <xsl:value-of select="$DocumentName"/>_Select.QuerySelect.Where.AddRange(form.WhereList);

            /* Відбір за період */
             if (form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Standart || (form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Filter &amp;&amp; form.Filter.IsUsePeriod))
            {
                Where? where = InterfaceGtk4.PeriodForJournal.SelectionByPeriod(Документи.<xsl:value-of select="$DocumentName"/>_Const.ДатаДок, form.Period.Period, form.Period.DateStart, form.Period.DateStop);
                if (where != null) <xsl:value-of select="$DocumentName"/>_Select.QuerySelect.Where.Add(where);
            }

            /* Cторінки */
            await form.SplitPages(<xsl:value-of select="$DocumentName"/>_Select.SplitSelectToPages, <xsl:value-of select="$DocumentName"/>_Select.QuerySelect, unigueIDSelect);
            uint selectPosition = 0;

            <!-- Вибрати дані -->
            await <xsl:value-of select="$DocumentName"/>_Select.Select();
            List&lt;DocumentRowJournal&gt; rows = new(<xsl:value-of select="$DocumentName"/>_Select.Count());
            while (<xsl:value-of select="$DocumentName"/>_Select.MoveNext())
            {
                Документи.<xsl:value-of select="$DocumentName"/>_Pointer? curr = <xsl:value-of select="$DocumentName"/>_Select.Current;
                if (curr != null)
                {
                    Dictionary&lt;string, object&gt; Fields = curr.Fields;
                    DocumentRowJournal row = DocumentRowJournal.New();
                    row.UniqueID = curr.UniqueID;
                    row.DeletionLabel = (bool)Fields["deletion_label"];
                    row.Spend = (bool)Fields["spend"];
                    <xsl:for-each select="Fields/Field">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValue"><xsl:with-param name="ConfTypeName"><xsl:value-of select="$DocumentName"/></xsl:with-param></xsl:call-template>);
                    </xsl:for-each>
                    <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                        <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", Fields["<xsl:value-of select="Name"/>"].ToString() ?? "");
                    </xsl:for-each>
                    rows.Add(row);
                    if (selectPosition == 0 &amp;&amp; row.UniqueID.Equals(unigueIDSelect)) selectPosition = (uint)rows.Count;
                }
            }
            form.Store.Splice(0, form.Store.GetNItems(), [.. rows], (uint)rows.Count);
            form.AfterLoadRecords(selectPosition);
        }
    }
        </xsl:for-each>
    #endregion
    </xsl:for-each>
}

namespace <xsl:value-of select="Configuration/NameSpaceGeneratedCode"/>.РегістриВідомостей.ТабличніСписки
{
    <xsl:for-each select="Configuration/RegistersInformation/RegisterInformation">
      <xsl:variable name="RegisterName" select="Name"/>
      <xsl:variable name="SelectType">RecordsSet</xsl:variable>
    #region REGISTER "<xsl:value-of select="$RegisterName"/>"
    
      <xsl:for-each select="TabularLists/TabularList">
        <xsl:variable name="TabularListName" select="Name"/>
    public static class <xsl:value-of select="$RegisterName"/>_<xsl:value-of select="$TabularListName"/>
    {
        public static void AddColumn(RegisterInformationFormJournalBase form)
        {
            <xsl:call-template name="AddColumnPeriod">
                <xsl:with-param name="RowType">RegisterInformationRowJournal</xsl:with-param>
            </xsl:call-template>
            <!--
            <xsl:call-template name="AddColumnOwner">
                <xsl:with-param name="RowType">RegisterInformationRowJournal</xsl:with-param>
            </xsl:call-template>
            -->
            <xsl:call-template name="AddColumnOwnerType">
                <xsl:with-param name="RowType">RegisterInformationRowJournal</xsl:with-param>
            </xsl:call-template>
            <xsl:call-template name="AddColumnOwnerName">
                <xsl:with-param name="RowType">RegisterInformationRowJournal</xsl:with-param>
            </xsl:call-template>
            
            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="RowType">RegisterInformationRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/Field" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="RowType">RegisterInformationRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/AdditionalField[Visible = 'True']" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnEmpty" />
        }

        public static void CreateFilter(RegisterInformationFormJournalBase form)
        {
            <xsl:call-template name="CreateFilter">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
            </xsl:call-template>
        }

        public static async Task LoadRecords(RegisterInformationFormJournalBase form)
        {
            form.BeforeLoadRecords();
            UniqueID? unigueIDSelect = form.SelectPointerItem;

            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">РегістриВідомостей</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="SelectType"><xsl:value-of select="$SelectType"/></xsl:with-param>
            </xsl:call-template>

            /* Відбори */
            if (form.WhereList != null) <xsl:value-of select="$RegisterName"/>_Select.QuerySelect.Where.AddRange(form.WhereList);

            /* Відбір за період */
            if (form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Standart || (form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Filter &amp;&amp; form.Filter.IsUsePeriod))
            {
                Where? where = InterfaceGtk4.PeriodForJournal.SelectionByPeriod("period", form.Period.Period, form.Period.DateStart, form.Period.DateStop);
                if (where != null) <xsl:value-of select="$RegisterName"/>_Select.QuerySelect.Where.Add(where);
            }

            /* Cторінки */
            await form.SplitPages(<xsl:value-of select="$RegisterName"/>_Select.SplitSelectToPages, <xsl:value-of select="$RegisterName"/>_Select.QuerySelect, unigueIDSelect);
            uint selectPosition = 0;

            <!-- Вибрати дані -->
            await <xsl:value-of select="$RegisterName"/>_Select.Read();
            List&lt;RegisterInformationRowJournal&gt; rows = new(<xsl:value-of select="$RegisterName"/>_Select.Records.Count);            
            foreach (<xsl:value-of select="$RegisterName"/>_<xsl:value-of select="$SelectType"/>.Record record in <xsl:value-of select="$RegisterName"/>_Select.Records)
            {
                RegisterInformationRowJournal row = RegisterInformationRowJournal.New();
                row.UniqueID = new UniqueID(record.UID);
                row.Period = record.Period;
                row.Owner = record.Owner;
                row.OwnerType = record.OwnerType;
                row.OwnerName = record.OwnerName;
                <xsl:for-each select="Fields/Field">
                    <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValueReg"><xsl:with-param name="VarName">record</xsl:with-param></xsl:call-template>);
                </xsl:for-each>
                <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                    <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", record.JoinItemValue["<xsl:value-of select="Name"/>"].ToString() ?? "");
                </xsl:for-each>
                rows.Add(row);
                if (selectPosition == 0 &amp;&amp; row.UniqueID.Equals(unigueIDSelect)) selectPosition = (uint)rows.Count;
            }
            form.Store.Splice(0, form.Store.GetNItems(), [.. rows], (uint)rows.Count);
            form.AfterLoadRecords(selectPosition);
        }
    }
	    </xsl:for-each>
    #endregion
    </xsl:for-each>
}

namespace <xsl:value-of select="Configuration/NameSpaceGeneratedCode"/>.РегістриНакопичення.ТабличніСписки
{
    <xsl:for-each select="Configuration/RegistersAccumulation/RegisterAccumulation">
      <xsl:variable name="RegisterName" select="Name"/>
      <xsl:variable name="SelectType">RecordsSet</xsl:variable>
    #region REGISTER "<xsl:value-of select="$RegisterName"/>"
    
      <xsl:for-each select="TabularLists/TabularList">
        <xsl:variable name="TabularListName" select="Name"/>
    public static class <xsl:value-of select="$RegisterName"/>_<xsl:value-of select="$TabularListName"/>
    {
        public static void AddColumn(RegisterAccumulationFormJournalBase form)
        {
            <xsl:call-template name="AddColumnIncome" />
            <xsl:call-template name="AddColumnPeriod">
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
            </xsl:call-template>
            <!--
            <xsl:call-template name="AddColumnOwner">
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
            </xsl:call-template>
            -->
            <xsl:call-template name="AddColumnOwnerType">
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
            </xsl:call-template>
            <xsl:call-template name="AddColumnOwnerName">
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
            </xsl:call-template>
            <xsl:call-template name="AddColumnOwnerLineNum">
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
            </xsl:call-template>
            
            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/Field" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/AdditionalField[Visible = 'True']" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnEmpty" />
        }

        public static void CreateFilter(RegisterAccumulationFormJournalBase form)
        {
            <xsl:call-template name="CreateFilter">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
            </xsl:call-template>
        }

        public static async Task LoadRecords(RegisterAccumulationFormJournalBase form)
        {
            form.BeforeLoadRecords();
            UniqueID? unigueIDSelect = form.SelectPointerItem;

            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">РегістриНакопичення</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="SelectType"><xsl:value-of select="$SelectType"/></xsl:with-param>
            </xsl:call-template>

            /* Відбори */
            if (form.WhereList != null) <xsl:value-of select="$RegisterName"/>_Select.QuerySelect.Where.AddRange(form.WhereList);

            /* Відбір за період */
            if (form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Standart || (form.TypeWhereState == InterfaceGtk4.FormJournal.TypeWhere.Filter &amp;&amp; form.Filter.IsUsePeriod))
            {
                Where? where = InterfaceGtk4.PeriodForJournal.SelectionByPeriod("period", form.Period.Period, form.Period.DateStart, form.Period.DateStop);
                if (where != null) <xsl:value-of select="$RegisterName"/>_Select.QuerySelect.Where.Add(where);
            }

            /* Cторінки */
            await form.SplitPages(<xsl:value-of select="$RegisterName"/>_Select.SplitSelectToPages, <xsl:value-of select="$RegisterName"/>_Select.QuerySelect, unigueIDSelect);
            uint selectPosition = 0;

            <!-- Вибрати дані -->
            await <xsl:value-of select="$RegisterName"/>_Select.Read();
            List&lt;RegisterAccumulationRowJournal&gt; rows = new(<xsl:value-of select="$RegisterName"/>_Select.Records.Count);            
            foreach (<xsl:value-of select="$RegisterName"/>_<xsl:value-of select="$SelectType"/>.Record record in <xsl:value-of select="$RegisterName"/>_Select.Records)
            {
                RegisterAccumulationRowJournal row = RegisterAccumulationRowJournal.New();
                row.UniqueID = new UniqueID(record.UID);
                row.Income = record.Income;
                row.Period = record.Period;
                row.Owner = record.Owner;
                row.OwnerType = record.OwnerType;
                row.OwnerName = record.OwnerName;
                row.OwnerLineNum = record.OwnerLineNum;
                <xsl:for-each select="Fields/Field">
                    <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValueReg"><xsl:with-param name="VarName">record</xsl:with-param></xsl:call-template>);
                </xsl:for-each>
                <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                    <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", record.JoinItemValue["<xsl:value-of select="Name"/>"].ToString() ?? "");
                </xsl:for-each>
                rows.Add(row);
                if (selectPosition == 0 &amp;&amp; row.UniqueID.Equals(unigueIDSelect)) selectPosition = (uint)rows.Count;
            }
            form.Store.Splice(0, form.Store.GetNItems(), [.. rows], (uint)rows.Count);
            form.AfterLoadRecords(selectPosition);
        }
    }
	    </xsl:for-each>
    #endregion
    </xsl:for-each>
}

namespace <xsl:value-of select="Configuration/NameSpaceGeneratedCode"/>.РегістриНакопичення.ДрукПроводок
{
    <xsl:for-each select="Configuration/RegistersAccumulation/RegisterAccumulation">
      <xsl:variable name="RegisterName" select="Name"/>
      <xsl:variable name="SelectType">RecordsSet</xsl:variable>
    #region REGISTER "<xsl:value-of select="$RegisterName"/>"
    
      <xsl:for-each select="PrintBalances/TabularLists/TabularList">
        <xsl:variable name="TabularListName" select="Name"/>
    public static class <xsl:value-of select="$RegisterName"/>_<xsl:value-of select="$TabularListName"/>
    {
        public static void AddColumn(RegisterAccumulationFormJournalSmall form)
        {
            <xsl:call-template name="AddColumnIncome" />
            <xsl:call-template name="AddColumnOwnerLineNum">
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
            </xsl:call-template>
                        
            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/Field" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnLabel">
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="RowType">RegisterAccumulationRowJournal</xsl:with-param>
                <xsl:with-param name="Fields" select="Fields/AdditionalField[Visible = 'True']" />
            </xsl:call-template>

            <xsl:call-template name="AddColumnEmpty" />
        }

        public static async Task LoadRecords(RegisterAccumulationFormJournalSmall form)
        {
            form.BeforeLoadRecords();
            
            /* Вибірка */
            <xsl:call-template name="Select">
                <xsl:with-param name="ConfTypeGroup">РегістриНакопичення</xsl:with-param>
                <xsl:with-param name="ConfTypeName"><xsl:value-of select="$RegisterName"/></xsl:with-param>
                <xsl:with-param name="SelectType"><xsl:value-of select="$SelectType"/></xsl:with-param>
            </xsl:call-template>

            /* Відбори */
            if (form.WhereList != null) <xsl:value-of select="$RegisterName"/>_Select.QuerySelect.Where.AddRange(form.WhereList);

            /* Cторінки */
            await form.SplitPages(<xsl:value-of select="$RegisterName"/>_Select.SplitSelectToPages, <xsl:value-of select="$RegisterName"/>_Select.QuerySelect, null);

            <!-- Вибрати дані -->
            await <xsl:value-of select="$RegisterName"/>_Select.Read();
            List&lt;RegisterAccumulationRowJournal&gt; rows = new(<xsl:value-of select="$RegisterName"/>_Select.Records.Count);
            foreach (<xsl:value-of select="$RegisterName"/>_<xsl:value-of select="$SelectType"/>.Record record in <xsl:value-of select="$RegisterName"/>_Select.Records)
            {
                RegisterAccumulationRowJournal row = RegisterAccumulationRowJournal.New();
                row.UniqueID = new UniqueID(record.UID);
                row.Income = record.Income;
                row.Period = record.Period;
                row.Owner = record.Owner;
                row.OwnerType = record.OwnerType;
                row.OwnerName = record.OwnerName;
                row.OwnerLineNum = record.OwnerLineNum;
                <xsl:for-each select="Fields/Field">
                    <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", <xsl:call-template name="FieldValueReg"><xsl:with-param name="VarName">record</xsl:with-param></xsl:call-template>);
                </xsl:for-each>
                <xsl:for-each select="Fields/AdditionalField[Visible = 'True']">
                    <xsl:text>row.Fields.Add("</xsl:text><xsl:value-of select="Name"/>", record.JoinItemValue["<xsl:value-of select="Name"/>"].ToString() ?? "");
                </xsl:for-each>
                rows.Add(row);
            }
            form.Store.Splice(0, form.Store.GetNItems(), [.. rows], (uint)rows.Count);
            form.AfterLoadRecords(0);
        }
    }
	    </xsl:for-each>
    #endregion
    </xsl:for-each>
}

  </xsl:template>
</xsl:stylesheet>