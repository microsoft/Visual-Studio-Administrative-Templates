// Copyright (c) Microsoft Corporation.
// Licensed under the MIT license.

#nullable enable

using Microsoft.VisualStudio.TestTools.UnitTesting;
using System;
using System.IO;
using System.Linq;
using System.Xml.Linq;

namespace UnitTests
{
    [TestClass]
    public class SsmsTemplateTests
    {
        private static readonly XNamespace PolicyNamespace = "http://schemas.microsoft.com/GroupPolicy/2006/07/PolicyDefinitions";

        [TestMethod]
        public void PoliciesWriteOnlyTheFiveSsmsMachineValues()
        {
            var template = LoadTemplate("SSMS.admx");
            var policies = template.Descendants(PolicyNamespace + "policy").ToList();
            CollectionAssert.AreEquivalent(
                new[] { "DisableCopilot", "DisableCopilotForIndividuals", "DisableAgentMode", "DisableMCP", "DisableBringYourOwnKeyNoAuth" },
                policies.Select(policy => (string)policy.Attribute("name")!).ToArray());
            Assert.AreEqual("Microsoft.Policies.SQLServerManagementStudio", (string?)template.Descendants(PolicyNamespace + "target").Single().Attribute("namespace"));

            foreach (var policy in policies)
            {
                Assert.AreEqual("Machine", (string?)policy.Attribute("class"));
                Assert.AreEqual(@"SOFTWARE\Policies\Microsoft\SQL Server Management Studio\Copilot", (string?)policy.Attribute("key"));
                Assert.AreEqual((string?)policy.Attribute("name"), (string?)policy.Attribute("valueName"));
                Assert.AreEqual("1", (string?)policy.Element(PolicyNamespace + "enabledValue")?.Element(PolicyNamespace + "decimal")?.Attribute("value"));
                Assert.AreEqual("0", (string?)policy.Element(PolicyNamespace + "disabledValue")?.Element(PolicyNamespace + "decimal")?.Attribute("value"));
                Assert.IsNull(policy.Element(PolicyNamespace + "elements"));
                Assert.IsNull(policy.Element(PolicyNamespace + "enabledList"));
                Assert.IsNull(policy.Element(PolicyNamespace + "disabledList"));
            }
        }

        [TestMethod]
        public void AllTemplateReferencesResolveWithoutTheVisualStudioTemplate()
        {
            var template = LoadTemplate("SSMS.admx");
            var resources = LoadTemplate(Path.Combine("en-US", "SSMS.adml"));
            var strings = resources.Descendants(PolicyNamespace + "string")
                .ToDictionary(element => (string)element.Attribute("id")!, element => element.Value);
            foreach (var attribute in template.Descendants().Attributes())
            {
                if (attribute.Value.StartsWith("$(string.", StringComparison.Ordinal))
                {
                    var id = attribute.Value.Substring(9, attribute.Value.Length - 10);
                    Assert.IsTrue(strings.ContainsKey(id), $"Missing language resource: {id}");
                    Assert.IsFalse(string.IsNullOrWhiteSpace(strings[id]), $"Empty language resource: {id}");
                }
            }

            foreach (var reference in template.Descendants(PolicyNamespace + "parentCategory"))
            {
                Assert.IsTrue(template.Descendants(PolicyNamespace + "category")
                    .Any(category => (string?)category.Attribute("name") == (string?)reference.Attribute("ref")));
            }

            foreach (var reference in template.Descendants(PolicyNamespace + "supportedOn").Where(element => element.Attribute("ref") != null))
            {
                Assert.IsTrue(template.Descendants(PolicyNamespace + "definition")
                    .Any(definition => (string?)definition.Attribute("name") == (string?)reference.Attribute("ref")));
            }
        }

        private static XDocument LoadTemplate(string name)
        {
            return XDocument.Load(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Templates", name));
        }
    }
}
