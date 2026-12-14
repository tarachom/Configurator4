<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="text" indent="yes" />

    <!-- Файл -->
    <xsl:param name="File" />

    <!-- Простори імен -->
    <xsl:param name="NameSpaceGeneratedCode" />
    <xsl:param name="NameSpace" />

    <xsl:template match="root">

        <xsl:choose>

            <xsl:when test="$File = 'TriggersTablePart'">
                <xsl:call-template name="TablePartTriggers" />
            </xsl:when>
            <xsl:when test="$File = 'TablePart'">
                <xsl:call-template name="TablePart" />
            </xsl:when>
            <xsl:when test="$File = 'List'">
                <xsl:call-template name="TablePartList" />
            </xsl:when>
            <xsl:when test="$File = 'Report'">
                <xsl:call-template name="TablePartReport" />
            </xsl:when>
            
        </xsl:choose>

    </xsl:template>

    <!-- Для задання типу поля -->
    <xsl:template name="FieldType">
        <xsl:choose>
            <xsl:when test="Type = 'string'">string</xsl:when>
            <xsl:when test="Type = 'string[]'">string[]</xsl:when>
            <xsl:when test="Type = 'integer'">int</xsl:when>
            <xsl:when test="Type = 'integer[]'">int[]</xsl:when>
            <xsl:when test="Type = 'numeric'">decimal</xsl:when>
            <xsl:when test="Type = 'numeric[]'">decimal[]</xsl:when>
            <xsl:when test="Type = 'boolean'">bool</xsl:when>
            <xsl:when test="Type = 'time'">TimeSpan</xsl:when>
            <xsl:when test="Type = 'date' or Type = 'datetime'">DateTime</xsl:when>
            <xsl:when test="Type = 'pointer'"><xsl:value-of select="substring-after(Pointer, '.')"/>_Pointer</xsl:when>
            <xsl:when test="Type = 'any_pointer'">Guid</xsl:when>
            <xsl:when test="Type = 'composite_pointer'">UuidAndText</xsl:when>
            <xsl:when test="Type = 'composite_text'">NameAndText</xsl:when>
            <xsl:when test="Type = 'enum'"><xsl:value-of select="substring-after(Pointer, '.')"/></xsl:when>
            <xsl:when test="Type = 'bytea'">byte[]</xsl:when>
            <xsl:when test="Type = 'uuid[]'">Guid[]</xsl:when>
        </xsl:choose>    
    </xsl:template>

    <!-- Для конструкторів. Значення поля по замовчуванню відповідно до типу -->
    <xsl:template name="DefaultFieldValue">
        <xsl:choose>
            <xsl:when test="Type = 'string'">""</xsl:when>
            <xsl:when test="Type = 'string[]' or Type = 'integer[]' or Type = 'numeric[]' or Type = 'bytea' or Type = 'uuid[]'">[]</xsl:when>
            <xsl:when test="Type = 'integer' or Type = 'numeric' or Type = 'enum'">0</xsl:when>
            <xsl:when test="Type = 'boolean'">false</xsl:when>
            <xsl:when test="Type = 'time'">DateTime.MinValue.TimeOfDay</xsl:when>
            <xsl:when test="Type = 'date' or Type = 'datetime'">DateTime.MinValue</xsl:when>
            <xsl:when test="Type = 'pointer'">new()<!--<xsl:value-of select="substring-after(Pointer, '.')"/>_Pointer()--></xsl:when>
            <xsl:when test="Type = 'any_pointer'">new()<!--Guid()--></xsl:when>
            <xsl:when test="Type = 'composite_pointer'">new()<!--UuidAndText()--></xsl:when>
            <xsl:when test="Type = 'composite_text'">new()<!--NameAndText()--></xsl:when>
        </xsl:choose>
    </xsl:template>

<!--- 
//
// ============================ Triggers ============================
//
-->

    <xsl:template name="TablePartTriggers">
        <xsl:variable name="TablePartName" select="TablePart/Name"/>

        <!-- Назви функцій -->
        <xsl:variable name="TriggerFunctions" select="TablePart/TriggerFunctions"/>

        <xsl:variable name="OwnerTypeName">
            <xsl:choose>
                <xsl:when test="TablePart/OwnerType = 'Directory'">Довідник</xsl:when>
                <xsl:when test="TablePart/OwnerType = 'Document'">Документ</xsl:when>
                <xsl:otherwise>[...]</xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:variable name="OwnerTypeNameSpace">
            <xsl:choose>
                <xsl:when test="TablePart/OwnerType = 'Directory'">Довідники</xsl:when>
                <xsl:when test="TablePart/OwnerType = 'Document'">Документи</xsl:when>
                <xsl:otherwise>[...]</xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:variable name="OwnerName" select="TablePart/OwnerName"/>

/*
        <xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_Triggers.cs
        Тригери табличної частини <xsl:value-of select="$TablePartName"/>
*/

using AccountingSoftware;

namespace <xsl:value-of select="$NameSpaceGeneratedCode"/>.<xsl:value-of select="$OwnerTypeNameSpace"/>;

static class <xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_Triggers
{
    public static Task <xsl:value-of select="$TriggerFunctions/BeforeSave"/>(<xsl:value-of select="$OwnerName"/>_Object <xsl:value-of select="$OwnerTypeName"/>Обєкт, <xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart ТабличнаЧастина)
    {
        return Task.CompletedTask;
    }

    public static Task <xsl:value-of select="$TriggerFunctions/AfterSave"/>(<xsl:value-of select="$OwnerName"/>_Object <xsl:value-of select="$OwnerTypeName"/>Обєкт, <xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart ТабличнаЧастина)
    {
        return Task.CompletedTask;
    }
}
    </xsl:template>

<!--- 
//
// ============================ Таблична Частина ============================
//
-->

    <!-- Таблична Частина -->
    <xsl:template name="TablePart">
        <xsl:variable name="TablePartName" select="TablePart/Name"/>
        <xsl:variable name="TablePartLatinName" select="TablePart/LatinName"/>
        <xsl:variable name="IncludeIconColumn" select="TablePart/IncludeIconColumn"/>
        <xsl:variable name="FieldsTL" select="TablePart/ElementFields/Field"/>

        <!-- Абстрактний клас -->
        <xsl:variable name="IsAbstract" select="TablePart/Abstract"/>
        <xsl:variable name="IsAbstractClass"><xsl:if test="$IsAbstract = 'True'">abstract</xsl:if></xsl:variable>
        <xsl:variable name="IsAbstractPrefix"><xsl:if test="$IsAbstract = 'True'">A_</xsl:if></xsl:variable>

        <xsl:variable name="OwnerExist" select="TablePart/OwnerExist"/>
        <xsl:variable name="OwnerName" select="TablePart/OwnerName"/>
        <xsl:variable name="OwnerLatinName" select="TablePart/OwnerLatinName"/>
        <xsl:variable name="OwnerType" select="TablePart/OwnerType"/>
        <xsl:variable name="OwnerTypeName">
            <xsl:choose>
                <xsl:when test="$OwnerType = 'Document'">Документи</xsl:when>
                <xsl:when test="$OwnerType = 'Directory'">Довідники</xsl:when>
            </xsl:choose>
        </xsl:variable>
        <xsl:variable name="OwnerBlockName">
            <xsl:if test="TablePart/OwnerType = 'Constant' and normalize-space(TablePart/OwnerBlockName) != ''">
                <xsl:value-of select="concat(normalize-space(TablePart/OwnerBlockName), '.')"/>
            </xsl:if>
        </xsl:variable>
        <xsl:variable name="OwnerBlockLatinName">
            <xsl:if test="TablePart/OwnerType = 'Constant' and normalize-space(TablePart/OwnerBlockLatinName) != ''">
                <xsl:value-of select="concat(normalize-space(TablePart/OwnerBlockLatinName), '_')"/>
            </xsl:if>
        </xsl:variable>
/*
        <xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/>.cs
        Таблична Частина

        <xsl:if test="$IsAbstract = 'True'">
//Приклад

using Gtk;
using InterfaceGtk4;
using AccountingSoftware;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Константи;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Довідники;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Документи;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Перелічення;

namespace <xsl:value-of select="$NameSpace"/>;

[GObject.Subclass&lt;<xsl:value-of select="$IsAbstractPrefix"/><xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/>&gt;("<xsl:value-of select="$OwnerBlockLatinName"/><xsl:value-of select="$OwnerLatinName"/>_TablePart_<xsl:value-of select="$TablePartLatinName"/>")]
public partial class <xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/> : <xsl:value-of select="$IsAbstractPrefix"/><xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/>
{
    partial void Initialize() { }

    #region Функції

    //protected override async Task ПісляДодаванняНового(ItemRow row) { }
    <xsl:for-each select="$FieldsTL[((Type = 'string' or Type = 'integer' or Type = 'numeric' or Type = 'boolean') and ReadOnly = '0') or
        Type = 'pointer' or Type = 'enum' or Type = 'date' or Type = 'datetime' or Type = 'time' or Type = 'composite_pointer']">
    //protected override async Task ПісляЗміни_<xsl:value-of select="Name"/>(ItemRow row) { }
    </xsl:for-each>

    #endregion

    public static <xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/> New()
    {
        <xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/> tablePart = NewWithProperties([]);
        tablePart.NotebookFunc = Program.BasicForm?.NotebookFunc;
        return tablePart;
    }
}
        </xsl:if>
*/

using Gtk;
using InterfaceGtk4;
using AccountingSoftware;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Константи;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Довідники;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Документи;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Перелічення;

namespace <xsl:value-of select="$NameSpace"/>;

[GObject.Subclass&lt;<xsl:value-of select="$OwnerType"/>FormTablePart&gt;("<xsl:value-of select="$IsAbstractPrefix"/><xsl:value-of select="$OwnerBlockLatinName"/><xsl:value-of select="$OwnerLatinName"/>_TablePart_<xsl:value-of select="$TablePartLatinName"/>")]
public <xsl:value-of select="$IsAbstractClass"/> partial class <xsl:value-of select="$IsAbstractPrefix"/><xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/> : <xsl:value-of select="$OwnerType"/>FormTablePart
{
    #region Модель даних
    
    [GObject.Subclass&lt;GObject.Object&gt;("<xsl:value-of select="$IsAbstractPrefix"/><xsl:value-of select="$OwnerBlockLatinName"/><xsl:value-of select="$OwnerLatinName"/>_TablePart_<xsl:value-of select="$TablePartLatinName"/>_ItemRow")]
    public partial class ItemRow : IRowSubclassTablePart
    {
        public static ItemRow New() =&gt; NewWithProperties([]);

        // Унікальний ідентифікатор
        public UniqueID UniqueID
        {
            get =&gt; UnigueID_;
            set
            {
                if (!UnigueID_.Equals(value))
                {
                    UnigueID_ = value;
                    Сhanged_UnigueID?.Invoke();
                }
            }
        }
        UniqueID UnigueID_ = new();
        public Action? Сhanged_UnigueID { get; set; } = null;

    <xsl:for-each select="$FieldsTL">
        /* <xsl:value-of select="Name"/> */
        <xsl:text>public </xsl:text>
        <xsl:call-template name="FieldType" />
        <xsl:text> </xsl:text>
        <xsl:value-of select="Name"/>
        {
            get =&gt; <xsl:value-of select="Name"/>_;
            set
            {
                if (!<xsl:value-of select="Name"/>_.Equals(value))
                {
                    <xsl:value-of select="Name"/>_ = value;
                    Сhanged_<xsl:value-of select="Name"/>?.Invoke();
                }
            }
        }
        <xsl:call-template name="FieldType" />
        <xsl:text> </xsl:text>
        <xsl:value-of select="Name"/>
        <xsl:text>_ = </xsl:text>
        <xsl:call-template name="DefaultFieldValue" />;
        public Action? Сhanged_<xsl:value-of select="Name"/> { get; set; } = null;

    </xsl:for-each>

        /*
        Функції
        */
        
        public GObject.Object Copy()
        {
            var row = New();
            <xsl:for-each select="$FieldsTL">
                <xsl:text>row.</xsl:text>
                <xsl:value-of select="Name"/>
                <xsl:text> = </xsl:text>
                <xsl:value-of select="Name"/>
                <xsl:choose>
                    <xsl:when test="Type = 'pointer' or Type = 'composite_pointer'">.Copy()</xsl:when>
                </xsl:choose>;
            </xsl:for-each>
            return row;
        }
    }

    #endregion

    #region Функції

    protected virtual Task ПісляДодаванняНового(ItemRow row) =&gt; Task.CompletedTask;
    <xsl:for-each select="$FieldsTL[((Type = 'string' or Type = 'integer' or Type = 'numeric' or Type = 'boolean') and ReadOnly = '0') or
        Type = 'pointer' or Type = 'enum' or Type = 'date' or Type = 'datetime' or Type = 'time' or Type = 'composite_pointer']">
    protected virtual Task ПісляЗміни_<xsl:value-of select="Name"/>(ItemRow row) =&gt; Task.CompletedTask;
    </xsl:for-each>

    #endregion

    <xsl:choose>
        <xsl:when test="$OwnerType = 'Constant'">
    <xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart Таблиця { get; set; } = new();
        </xsl:when>
        <xsl:otherwise>
    public <xsl:value-of select="$OwnerName"/>_Object? ЕлементВласник { get; set; }
        </xsl:otherwise>
    </xsl:choose>
    
    protected override Gio.ListStore Store { get; } = Gio.ListStore.New(ItemRow.GetGType());

    partial void Initialize()
    {
        MultiSelection model = MultiSelection.New(Store);
        model.OnSelectionChanged += GridOnSelectionChanged;

        Grid.Model = model;
    }
    <xsl:if test="$IsAbstract = 'False'">
    public static <xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/> New()
    {
        <xsl:value-of select="$OwnerName"/>_ТабличнаЧастина_<xsl:value-of select="$TablePartName"/> tablePart = NewWithProperties([]);
        tablePart.NotebookFunc = Program.BasicForm?.NotebookFunc;
        return tablePart;
    }
    </xsl:if>
    protected override void Columns()
    {
        <!--
        <xsl:if test="$IncludeIconColumn = '1'">
        //Image
        {
            SignalListItemFactory factory = SignalListItemFactory.New();
            factory.OnBind += (_, args) =&gt;
            {
                ListItem listItem = (ListItem)args.Object;
                ItemRow? row = (ItemRow?)listItem.Item;
                listItem.SetChild(ImageTablePartCell.NewForPixbuf(InterfaceGtk4.Icon.ForTabularLists.Normal));
            };
            ColumnViewColumn column = ColumnViewColumn.New("", factory);
            Grid.AppendColumn(column);
        }
        </xsl:if>
        -->
        <xsl:for-each select="$FieldsTL">
            <xsl:variable name="CellName">
                <xsl:choose>
                    <xsl:when test="Type = 'string' and ReadOnly = '0'">TextTablePartCell</xsl:when>
                    <xsl:when test="Type = 'integer' and ReadOnly = '0'">IntegerTablePartCell</xsl:when>
                    <xsl:when test="Type = 'numeric' and ReadOnly = '0'">NumericTablePartCell</xsl:when>
                    <xsl:when test="Type = 'boolean'">CheckTablePartCell</xsl:when>
                    <xsl:when test="Type = 'pointer'"><xsl:value-of select="substring-after(Pointer, '.')"/>_PointerTablePartCell</xsl:when>
                    <xsl:when test="Type = 'enum'">DropDownTablePartCell</xsl:when>
                    <xsl:when test="Type = 'date' or Type = 'datetime'">DateTimeTablePartCell</xsl:when>
                    <xsl:when test="Type = 'time'">TimeTablePartCell</xsl:when>
                    <xsl:when test="Type = 'composite_pointer'">CompositePointerControlTablePartCell</xsl:when>
                    <xsl:otherwise>LabelTablePartCell</xsl:otherwise>
                </xsl:choose>
            </xsl:variable>
        //<xsl:value-of select="Name"/>
        {
            SignalListItemFactory factory = SignalListItemFactory.New();
            factory.OnSetup += (_, args) =&gt;
            {
                if (args.Object is not ListItem listItem) return;
                var cell = <xsl:value-of select="$CellName"/>.<xsl:choose>
                    <xsl:when test="Type = 'enum'">NewWithValues(ПсевдонімиПерелічення.<xsl:value-of select="substring-after(Pointer, '.')"/>_Dict())</xsl:when>
                    <xsl:otherwise>New()</xsl:otherwise>
                </xsl:choose>;
                <xsl:choose>
                    <xsl:when test="(Type = 'integer' or Type = 'numeric') and ReadOnly = '1'">
                cell.Halign = Align.End;
                    </xsl:when>
                    <xsl:when test="Type = 'boolean'">
                cell.Halign = Align.Center;
                    </xsl:when>
                    <xsl:when test="Type = 'date'">
                cell.OnlyDate = true;
                    </xsl:when>
                    <xsl:when test="Type = 'composite_pointer'">
                cell.BoundConfType = "<xsl:value-of select="$OwnerTypeName"/>.<xsl:value-of select="$OwnerName"/>.<xsl:value-of select="$TablePartName"/>.<xsl:value-of select="Name"/>";
                    </xsl:when>
                </xsl:choose>
                listItem.Child = cell;
            };
            factory.OnBind += (_, args) =&gt;
            {
                if (args.Object is not ListItem listItem) return;
                if (listItem.Child is not <xsl:value-of select="$CellName"/> cell) return;
                if (listItem.Item is not ItemRow row) return;
                <xsl:choose>
                    <xsl:when test="(Type = 'string' or Type = 'integer' or Type = 'numeric' or Type = 'boolean') and ReadOnly = '0'">
                cell.OnСhanged = async () =&gt; //Із комірки в модель -&gt;
                {
                    row.<xsl:value-of select="Name"/> = cell.Value;
                    await ПісляЗміни_<xsl:value-of select="Name"/>(row);
                };
                (row.Сhanged_<xsl:value-of select="Name"/> = () =&gt; cell.Value = row.<xsl:value-of select="Name"/>).Invoke(); //&lt;- Із моделі в комірку 
                    </xsl:when>
                    <xsl:when test="Type = 'pointer'">
                    <xsl:if test="normalize-space(DirectoryOwner) != ''">
                        <xsl:variable name="DirectoryOwner" select="substring-after(DirectoryOwner, '.')"/>
                        <xsl:if test="count($FieldsTL[Name = $DirectoryOwner]) = 1">
                cell.BeforeClickOpenFunc = () =&gt; cell.Власник  = row.<xsl:value-of select="$DirectoryOwner"/>;
                        </xsl:if>
                    </xsl:if>
                cell.OnSelect = async () =&gt; //Із комірки в модель -&gt;
                {
                    row.<xsl:value-of select="Name"/> = cell.Pointer;
                    await ПісляЗміни_<xsl:value-of select="Name"/>(row);
                };
                (row.Сhanged_<xsl:value-of select="Name"/> = () =&gt; cell.Pointer = row.<xsl:value-of select="Name"/>).Invoke(); //&lt;- Із моделі в комірку 
                    </xsl:when>
                    <xsl:when test="Type = 'enum'">
                cell.OnСhanged = async () =&gt; //Із комірки в модель -&gt;
                {
                    row.<xsl:value-of select="Name"/> = ПсевдонімиПерелічення.<xsl:value-of select="substring-after(Pointer, '.')"/>_FindByName(cell.Value);
                    await ПісляЗміни_<xsl:value-of select="Name"/>(row);
                };
                (row.Сhanged_<xsl:value-of select="Name"/> = () =&gt; cell.Value = row.<xsl:value-of select="Name"/>.ToString()).Invoke(); //&lt;- Із моделі в комірку 
                    </xsl:when>
                    <xsl:when test="Type = 'date' or Type = 'datetime' or Type = 'time'">
                cell.OnСhanged = async () =&gt; //Із комірки в модель -&gt;
                {
                    row.<xsl:value-of select="Name"/> = cell.Value;
                    await ПісляЗміни_<xsl:value-of select="Name"/>(row);
                };
                (row.Сhanged_<xsl:value-of select="Name"/> = () =&gt; cell.Value = row.<xsl:value-of select="Name"/>).Invoke(); //&lt;- Із моделі в комірку 
                    </xsl:when>
                    <xsl:when test="Type = 'composite_pointer'">
                cell.OnSelect = async () =&gt; //Із комірки в модель -&gt;
                {
                    row.<xsl:value-of select="Name"/> = cell.Pointer;
                    await ПісляЗміни_<xsl:value-of select="Name"/>(row);
                };
                (row.Сhanged_<xsl:value-of select="Name"/> = () =&gt; cell.Pointer = row.<xsl:value-of select="Name"/>).Invoke(); //&lt;- Із моделі в комірку 
                    </xsl:when>
                    <xsl:otherwise>
                (row.Сhanged_<xsl:value-of select="Name"/> = () =&gt; cell.SetText(row.<xsl:value-of select="Name"/>)).Invoke(); //&lt;- Із моделі в комірку 
                    </xsl:otherwise>
                </xsl:choose>
            };
            factory.OnUnbind += (_, args) =&gt;
            {
                if (args.Object is not ListItem listItem) return;
                if (listItem.Child is not <xsl:value-of select="$CellName"/> cell) return;
                if (listItem.Item is not ItemRow row) return;
                <xsl:choose>
                    <xsl:when test="(Type = 'string' or Type = 'integer' or Type = 'numeric' or Type = 'boolean') and ReadOnly = '0'">
                cell.OnСhanged = null;
                    </xsl:when>
                    <xsl:when test="Type = 'pointer' or Type = 'composite_pointer'">
                        <xsl:if test="Type = 'pointer' and normalize-space(DirectoryOwner) != ''">
                            <xsl:variable name="DirectoryOwner" select="substring-after(DirectoryOwner, '.')"/>
                            <xsl:if test="count($FieldsTL[Name = $DirectoryOwner]) = 1">
                cell.BeforeClickOpenFunc = null;
                            </xsl:if>
                        </xsl:if>
                cell.OnSelect = null;   
                    </xsl:when>
                    <xsl:when test="Type = 'enum' or Type = 'date' or Type = 'datetime' or Type = 'time'">
                cell.OnСhanged = null;
                    </xsl:when>
                </xsl:choose>    
                row.Сhanged_<xsl:value-of select="Name"/> = null;
            };
            ColumnViewColumn column = ColumnViewColumn.New("<xsl:value-of select="Caption"/>", factory);
            column.Resizable = true;
            <xsl:if test="Size != 0">
            column.FixedWidth = <xsl:value-of select="Size"/>;
            </xsl:if>
            Grid.AppendColumn(column);
        }
        </xsl:for-each>
        { /* Пуста колонка для заповнення вільного простору */
            ColumnViewColumn column = ColumnViewColumn.New(null, null);
            column.Resizable = true;
            column.Expand = true;
            Grid.AppendColumn(column);
        }
    }

    //З таб частин в модель
    protected ItemRow[] ToItemRows(List&lt;<xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.Record&gt; records) =&gt; [.. records.Select(x =&gt;
    {
        var row = ItemRow.New();
        row.UniqueID = new(x.UID);
        <xsl:for-each select="$FieldsTL">
            <xsl:text>row.</xsl:text><xsl:value-of select="Name"/> = x.<xsl:value-of select="Name"/>;
        </xsl:for-each>
        return row;
    })];

    //З моделі в таб частину
    protected List&lt;<xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.Record&gt; ToRecords()
    {
        uint nitems = Store.GetNItems();
        List&lt;<xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.Record&gt; rows = [with((int)nitems)];
        for (uint i = 0; i &lt; nitems; i++)
            if (Store.GetObject(i) is ItemRow row)
                rows.Add(new()
                {
                    UID = row.UniqueID.UGuid,
                    <xsl:for-each select="$FieldsTL">
                        <xsl:value-of select="Name"/> = row.<xsl:value-of select="Name"/>,
                    </xsl:for-each>
                });
        return rows;
    }

    public override async Task LoadRecords()
    {
        <xsl:choose>
            <xsl:when test="$OwnerType = 'Constant'">
        Таблиця.FillJoin();
        await Таблиця.Read();
            </xsl:when>
            <xsl:otherwise>
        if (ЕлементВласник != null) <!-- відкриття if -->
        {
            <xsl:variable name="OrderFields">
                <xsl:for-each select="$FieldsTL[AutomaticNumbering = '1']">
                    <xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.<xsl:value-of select="Name"/>
                    <xsl:text>,</xsl:text>
                </xsl:for-each>
            </xsl:variable>
            ЕлементВласник.<xsl:value-of select="$TablePartName"/>_TablePart.FillJoin([<xsl:value-of select="$OrderFields"/>]);
            await ЕлементВласник.<xsl:value-of select="$TablePartName"/>_TablePart.Read();
            </xsl:otherwise>
        </xsl:choose>

            <xsl:variable name="LoadPrefix">
                <xsl:choose>
                    <xsl:when test="$OwnerType = 'Constant'">Таблиця</xsl:when>
                    <xsl:otherwise>ЕлементВласник.<xsl:value-of select="$TablePartName"/>_TablePart</xsl:otherwise>
                </xsl:choose>
            </xsl:variable>
            UpdateStore(ToItemRows(<xsl:value-of select="$LoadPrefix"/>.Records));
        
        <xsl:if test="$OwnerType != 'Constant'">}</xsl:if><!-- закриття if -->
    }

    public override async Task SaveRecords()
    {
        <xsl:if test="$OwnerType != 'Constant'"><!-- відкриття if -->
        if (ЕлементВласник != null)
        {
        </xsl:if>

            <xsl:variable name="SavePrefix">
                <xsl:choose>
                    <xsl:when test="$OwnerType = 'Constant'">Таблиця</xsl:when>
                    <xsl:otherwise>ЕлементВласник.<xsl:value-of select="$TablePartName"/>_TablePart</xsl:otherwise>
                </xsl:choose>
            </xsl:variable>

            <xsl:value-of select="$SavePrefix"/>.Records.Clear();
            <xsl:value-of select="$SavePrefix"/>.Records.AddRange(ToRecords());
            await <xsl:value-of select="$SavePrefix"/>.Save(true);
            UpdateStore(ToItemRows(<xsl:value-of select="$SavePrefix"/>.Records));

        <xsl:if test="$OwnerType != 'Constant'">}</xsl:if><!-- закриття if -->
    }

    public override async Task&lt;bool&gt; NewRecord()
    {
        ItemRow row = ItemRow.New();
        await ПісляДодаванняНового(row);
        
        Store.Append(row);
        return true;
    }
}
    </xsl:template>

<!--- 
//
// ============================ Список ============================
//
-->

    <!-- Список -->
    <xsl:template name="TablePartList">
        <xsl:variable name="TablePartName" select="TablePart/Name"/>
        <!--<xsl:variable name="Fields" select="TablePart/Fields/Field"/>-->



    </xsl:template>

<!--- 
//
// ============================ Звіт ============================
//
-->

    <!-- Список -->
    <xsl:template name="TablePartReport">
        <xsl:variable name="TablePartName" select="TablePart/Name"/>
        <xsl:variable name="FieldsTL" select="TablePart/ElementFields/Field"/>

        <xsl:variable name="OwnerName" select="TablePart/OwnerName"/>
        <xsl:variable name="OwnerBlockName">
            <xsl:if test="TablePart/OwnerType = 'Constant' and normalize-space(TablePart/OwnerBlockName) != ''">
                <xsl:value-of select="concat(normalize-space(TablePart/OwnerBlockName), '.')"/>
            </xsl:if>
        </xsl:variable>
/*
        <xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_Звіт.cs
        Звіт
*/

using Gtk;
using InterfaceGtk3;
using AccountingSoftware;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Константи;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Довідники;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.Документи;
using <xsl:value-of select="$NameSpaceGeneratedCode"/>.РегістриНакопичення;

namespace <xsl:value-of select="$NameSpace"/>
{
    public static class <xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_Звіт
    {
        public static async Task Сформувати()
        {
            <xsl:variable name="CountFieldsTL" select="count(TablePart/ElementFields/Field)"/>
            string query = $@"
SELECT
    <xsl:for-each select="$FieldsTL">
    <xsl:choose>
        <xsl:when test="Type = 'pointer'">
            <xsl:variable name="name" select="Name" />
            <xsl:variable name="nameGroup" select="substring-before(Pointer, '.')" />
            <xsl:variable name="namePointer" select="substring-after(Pointer, '.')" />
            <xsl:variable name="index">
                <xsl:for-each select="$FieldsTL[Type = 'pointer' and $namePointer = substring-after(Pointer, '.')]">
                    <xsl:if test="$name = Name and position() &gt; 1"><xsl:value-of select="position()"/></xsl:if>
                </xsl:for-each>
            </xsl:variable>
            <xsl:value-of select="$TablePartName"/>.{<xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.<xsl:value-of select="Name"/>} AS <xsl:value-of select="Name"/>,
            <xsl:choose>
                <xsl:when test="PresetntationFields/@Count = 1">
                    <xsl:value-of select="$nameGroup"/>_<xsl:value-of select="$namePointer"/><xsl:value-of select="$index"/>.{<xsl:value-of select="$namePointer"/>_Const.<xsl:value-of select="PresetntationFields/Field"/><xsl:text>}</xsl:text>
                </xsl:when>
                <xsl:when test="PresetntationFields/@Count &gt; 1">
                    <xsl:text>concat_ws (', '</xsl:text>
                    <xsl:for-each select="PresetntationFields/Field">
                        <xsl:value-of select="concat(', ', $nameGroup, '_', $namePointer, $index, '.{', $namePointer, '_Const.', text(), '}')"/>
                    </xsl:for-each>
                    <xsl:text>)</xsl:text>
                </xsl:when>
                <xsl:otherwise>'#'</xsl:otherwise>
            </xsl:choose> AS <xsl:value-of select="concat(Name, '_Назва')"/>
        </xsl:when>
        <xsl:otherwise>
            <xsl:value-of select="$TablePartName"/>.{<xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.<xsl:value-of select="Name"/>} AS <xsl:value-of select="Name"/>
        </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="position() != $CountFieldsTL">,
    </xsl:if>
    </xsl:for-each>
FROM
    {<xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.TABLE} AS <xsl:value-of select="$TablePartName"/>
    <xsl:for-each select="$FieldsTL[Type = 'pointer']">
        <xsl:variable name="name" select="Name" />
        <xsl:variable name="nameGroup" select="substring-before(Pointer, '.')" />
        <xsl:variable name="namePointer" select="substring-after(Pointer, '.')" />
        <xsl:variable name="index">
            <xsl:for-each select="$FieldsTL[Type = 'pointer' and $namePointer = substring-after(Pointer, '.')]">
                <xsl:if test="$name = Name and position() &gt; 1"><xsl:value-of select="position()"/></xsl:if>
            </xsl:for-each>
        </xsl:variable>
    LEFT JOIN {<xsl:value-of select="$namePointer"/>_Const.TABLE} AS <xsl:value-of select="$nameGroup"/>_<xsl:value-of select="$namePointer"/><xsl:value-of select="$index"/> ON <xsl:value-of select="$nameGroup"/>_<xsl:value-of select="$namePointer"/><xsl:value-of select="$index"/>.uid = 
        <xsl:value-of select="$TablePartName"/>.{<xsl:value-of select="$OwnerBlockName"/><xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_TablePart.<xsl:value-of select="Name"/>}
    </xsl:for-each>
";
            ЗвітСторінка Звіт = new ЗвітСторінка()
            {
                ReportName = "<xsl:value-of select="$OwnerName"/>_<xsl:value-of select="$TablePartName"/>_Звіт",
                Caption = "<xsl:value-of select="$TablePartName"/>",
                Query = query,
                GetInfo = () =&gt; Task.FromResult("")
            };

            <xsl:for-each select="$FieldsTL">
                <xsl:choose>
                    <xsl:when test="Type = 'pointer'">
                        <xsl:variable name="namePointer" select="substring-after(Pointer, '.')" />
                        <xsl:text>Звіт.ColumnSettings.Add("</xsl:text><xsl:value-of select="Name"/>_Назва", new("<xsl:value-of select="Caption"/>", "<xsl:value-of select="Name"/>", <xsl:value-of select="$namePointer"/>_Const.POINTER));
                    </xsl:when>
                    <xsl:when test="Type = 'integer' or Type = 'numeric'">
                        <xsl:text>Звіт.ColumnSettings.Add("</xsl:text><xsl:value-of select="Name"/>", new("<xsl:value-of select="Caption"/>", "", "", 1, ЗвітСторінка.ФункціяДляКолонкиБазоваДляЧисла));
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:text>Звіт.ColumnSettings.Add("</xsl:text><xsl:value-of select="Name"/>", new("<xsl:value-of select="Caption"/>"));
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:for-each>
            await Звіт.Select();

            Звіт.FillTreeView();
            await Звіт.View(Program.GeneralNotebook);
        }
    }
}
    </xsl:template>

</xsl:stylesheet>