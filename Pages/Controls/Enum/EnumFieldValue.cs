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

using Gtk;
using GObject;
using AccountingSoftware;
using InterfaceGtk4;

namespace Configurator;

/// <summary>
/// Значення перелічення
/// </summary>
[Subclass<Box>("EnumFieldValue")]
[Template<AssemblyResource>("EnumFieldValue.ui")]
public partial class EnumFieldValue
{
    [Connect("entry_value")] Entry entryValue;

    public static EnumFieldValue New() => NewWithProperties([]);

    public void SetValue(int value) => entryValue.SetText(value.ToString());

}