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
using GtkSource;

namespace Configurator;

/// <summary>
/// Підсвітка коду
/// </summary>
[Subclass<Box>("CodeView")]
[Template<AssemblyResource>("CodeView.ui")]
public partial class CodeView
{
    [Connect("scroll_view")] ScrolledWindow scrollView;
    [Connect("source_view")] View sourceView;

    GtkSource.Buffer SourceBuffer = GtkSource.Buffer.New(null);

    partial void Initialize()
    {
        sourceView.SetBuffer(SourceBuffer);

        //Виправлення багу із пропаданням повзунків при прокручуванні тексту
        scrollView.Vadjustment?.OnValueChanged += (_, _) => GLib.Functions.IdleAdd(0, () =>
        {
            if (scrollView.Visible) scrollView.QueueResize();
            return false;
        });
    }

    public static CodeView NewWithLang(string lang)
    {
        CodeView view = NewWithProperties([]);
        view.SetLanguage(lang);

        return view;
    }

    /// <summary>
    /// Задає мову
    /// </summary>
    /// <param name="lang"></param>
    public void SetLanguage(string lang) =>
        SourceBuffer.SetLanguage(LanguageManager.New().GetLanguage(lang));

    /// <summary>
    /// Значення
    /// </summary>
    public string Value
    {
        get => SourceBuffer.Text ?? "";
        set => SourceBuffer.Text = value;
    }
}