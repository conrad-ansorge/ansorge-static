<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:mam="whatever" xmlns:xs="http://www.w3.org/2001/XMLSchema" version="2.0"
    exclude-result-prefixes="xsl tei xs mam">
    <xsl:output encoding="UTF-8" media-type="text/html" method="xhtml" version="1.0" indent="yes"
        omit-xml-declaration="yes"/>
    <xsl:import href="./partials/html_navbar.xsl"/>
    <xsl:import href="./partials/html_head.xsl"/>
    <xsl:import href="./partials/html_footer.xsl"/>
    <xsl:import href="./partials/tabulator_js.xsl"/>
    <xsl:import href="./partials/tabulator_dl_buttons.xsl"/>

    <!-- Konzertkalender: listEvent/listEvent (Lebensabschnitt mit head)/event.
         event[@type='kommentar'] sind Pressestimmen u. Ä., die sich auf den
         jeweils vorangehenden Auftritt beziehen. -->

    <xsl:variable name="pmb-base" select="'https://pmb.acdh.oeaw.ac.at/entity/'"/>

    <xsl:template match="/">
        <xsl:variable name="doc_title" select="'Auftritte'"/>
        <xsl:variable name="auftritte"
            select="descendant::tei:event[@xml:id and not(@type = 'kommentar')]"/>
        <xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;</xsl:text>
        <html xmlns="http://www.w3.org/1999/xhtml" style="hyphens: auto;" lang="de" xml:lang="de">
            <head>
                <xsl:call-template name="html_head">
                    <xsl:with-param name="html_title" select="$doc_title"/>
                </xsl:call-template>
            </head>
            <body class="page">
                <div class="hfeed site" id="page">
                    <xsl:call-template name="nav_bar"/>
                    <div class="container">
                        <div class="card">
                            <div class="card-header" style="text-align:center">
                                <h1>
                                    <xsl:value-of select="$doc_title"/>
                                </h1>
                                <p>
                                    <xsl:value-of
                                        select="normalize-space(//tei:titleStmt/tei:title[1])"/>
                                    <xsl:text>, bearbeitet von </xsl:text>
                                    <xsl:value-of
                                        select="normalize-space(//tei:titleStmt/tei:author[1])"/>
                                    <xsl:if test="//tei:titleStmt/tei:respStmt/tei:name">
                                        <xsl:text> unter Mitwirkung von </xsl:text>
                                        <xsl:value-of
                                            select="string-join(//tei:titleStmt/tei:respStmt/tei:name/normalize-space(.), ', ')"
                                        />
                                    </xsl:if>
                                </p>
                                <p>
                                    <span id="counter1"/> von <span id="counter2"/> Auftritten </p>
                            </div>
                            <div class="card-body">
                                <table class="table table-sm display" id="tabulator-table-event">
                                    <thead>
                                        <tr>
                                            <th scope="col">datum</th>
                                            <th scope="col">ort</th>
                                            <th scope="col">anlass</th>
                                            <th scope="col">komponisten</th>
                                            <th scope="col">abschnitt</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <xsl:for-each select="$auftritte">
                                            <xsl:variable name="d" select="tei:desc[1]"/>
                                            <tr>
                                                <td>
                                                  <span hidden="true">
                                                  <xsl:value-of select="mam:sortdate(.)"/>
                                                  </span>
                                                  <a href="{@xml:id}.html">
                                                  <xsl:value-of
                                                  select="normalize-space($d/tei:date[1])"/>
                                                  </a>
                                                </td>
                                                <td>
                                                  <xsl:value-of
                                                  select="normalize-space($d/tei:placeName[1])"/>
                                                </td>
                                                <td>
                                                  <xsl:value-of
                                                  select="normalize-space($d/tei:desc[@type = 'anlass'][1])"
                                                  />
                                                </td>
                                                <td>
                                                  <xsl:value-of
                                                  select="string-join(distinct-values($d/tei:desc[@type = 'programm']//tei:rs[@type = 'person']/normalize-space(.)), '; ')"
                                                  />
                                                </td>
                                                <td>
                                                  <xsl:value-of select="mam:abschnitt(.)"/>
                                                </td>
                                            </tr>
                                        </xsl:for-each>
                                    </tbody>
                                </table>
                                <xsl:call-template name="tabulator_dl_buttons"/>
                            </div>
                        </div>
                    </div>
                    <xsl:call-template name="html_footer"/>
                    <xsl:call-template name="tabulator_event_js"/>
                </div>
            </body>
        </html>

        <!-- Einzelseiten -->
        <xsl:for-each select="$auftritte">
            <xsl:variable name="pos" select="position()"/>
            <xsl:variable name="prev" select="$auftritte[$pos - 1]"/>
            <xsl:variable name="next" select="$auftritte[$pos + 1]"/>
            <xsl:variable name="d" select="tei:desc[1]"/>
            <xsl:variable name="title"
                select="normalize-space(string-join(($d/tei:date[1], $d/tei:placeName[1]), ', '))"/>
            <xsl:variable name="current" select="."/>
            <!-- Kommentare: unmittelbar folgende event[@type='kommentar'] bis zum nächsten Auftritt -->
            <xsl:variable name="kommentare"
                select="following-sibling::tei:event[@type = 'kommentar'][preceding-sibling::tei:event[not(@type = 'kommentar')][1] is $current]"/>
            <!-- Kommentare am Beginn eines Abschnitts (vor dem ersten Auftritt) -->
            <xsl:variable name="vorbemerkungen"
                select="if (preceding-sibling::tei:event[not(@type = 'kommentar')]) then () else preceding-sibling::tei:event[@type = 'kommentar']"/>
            <xsl:result-document href="{@xml:id}.html">
                <xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;</xsl:text>
                <html xmlns="http://www.w3.org/1999/xhtml" style="hyphens: auto;" lang="de"
                    xml:lang="de">
                    <head>
                        <xsl:call-template name="html_head">
                            <xsl:with-param name="html_title" select="$title"/>
                        </xsl:call-template>
                    </head>
                    <body class="page">
                        <div class="hfeed site" id="page">
                            <xsl:call-template name="nav_bar"/>
                            <div class="container">
                                <div class="card">
                                    <div class="card-header">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <div>
                                                <xsl:if test="$prev">
                                                  <a href="{$prev/@xml:id}.html"
                                                  title="Vorheriger Auftritt"
                                                  aria-label="Vorheriger Auftritt">
                                                  <i class="bi bi-chevron-left"/>
                                                  </a>
                                                </xsl:if>
                                            </div>
                                            <div style="text-align:center">
                                                <p class="mb-1">
                                                  <a href="listevent.html">Auftritte</a>
                                                  <xsl:text> · </xsl:text>
                                                  <xsl:value-of select="mam:abschnitt(.)"/>
                                                </p>
                                                <h1>
                                                  <xsl:value-of
                                                  select="normalize-space($d/tei:date[1])"/>
                                                </h1>
                                                <h2 class="h4">
                                                  <xsl:value-of
                                                  select="normalize-space($d/tei:placeName[1])"/>
                                                </h2>
                                            </div>
                                            <div>
                                                <xsl:if test="$next">
                                                  <a href="{$next/@xml:id}.html"
                                                  title="Nächster Auftritt"
                                                  aria-label="Nächster Auftritt">
                                                  <i class="bi bi-chevron-right"/>
                                                  </a>
                                                </xsl:if>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="card-body">
                                        <xsl:if test="$vorbemerkungen">
                                            <div class="alert alert-secondary">
                                                <h3 class="h6">Zum Abschnitt</h3>
                                                <xsl:for-each select="$vorbemerkungen/tei:p">
                                                  <p class="mb-1">
                                                  <xsl:apply-templates/>
                                                  </p>
                                                </xsl:for-each>
                                            </div>
                                        </xsl:if>
                                        <table class="table">
                                            <tbody>
                                                <xsl:if test="$d/tei:time">
                                                  <tr>
                                                  <th>Uhrzeit</th>
                                                  <td>
                                                  <xsl:value-of
                                                  select="string-join($d/tei:time/normalize-space(.), '; ')"
                                                  />
                                                  </td>
                                                  </tr>
                                                </xsl:if>
                                                <xsl:if test="$d/tei:desc[@type = 'anlass']">
                                                  <tr>
                                                  <th>Anlass</th>
                                                  <td>
                                                  <xsl:for-each
                                                  select="$d/tei:desc[@type = 'anlass']">
                                                  <xsl:apply-templates/>
                                                  <xsl:if test="position() != last()">
                                                  <br/>
                                                  </xsl:if>
                                                  </xsl:for-each>
                                                  </td>
                                                  </tr>
                                                </xsl:if>
                                                <xsl:if test="$d/tei:rs[@type = 'fluegel']">
                                                  <tr>
                                                  <th>Flügel</th>
                                                  <td>
                                                  <xsl:value-of
                                                  select="string-join($d/tei:rs[@type = 'fluegel']/normalize-space(.), '; ')"
                                                  />
                                                  </td>
                                                  </tr>
                                                </xsl:if>
                                                <xsl:if test="$d/tei:desc[@type = 'programm']">
                                                  <tr>
                                                  <th>Programm</th>
                                                  <td>
                                                  <xsl:apply-templates
                                                  select="$d/tei:desc[@type = 'programm']/node()"/>
                                                  </td>
                                                  </tr>
                                                </xsl:if>
                                                <xsl:if test="tei:listBibl/tei:bibl">
                                                  <tr>
                                                  <th>Quellen</th>
                                                  <td>
                                                  <ul class="list-unstyled mb-0">
                                                  <xsl:for-each select="tei:listBibl/tei:bibl">
                                                  <li>
                                                  <xsl:apply-templates/>
                                                  </li>
                                                  </xsl:for-each>
                                                  </ul>
                                                  </td>
                                                  </tr>
                                                </xsl:if>
                                            </tbody>
                                        </table>
                                        <xsl:if test="$kommentare">
                                            <h3 class="h5">Kommentar</h3>
                                            <xsl:for-each select="$kommentare">
                                                <xsl:for-each select="tei:p">
                                                  <p>
                                                  <xsl:apply-templates/>
                                                  </p>
                                                </xsl:for-each>
                                            </xsl:for-each>
                                        </xsl:if>
                                    </div>
                                </div>
                            </div>
                            <xsl:call-template name="html_footer"/>
                        </div>
                    </body>
                </html>
            </xsl:result-document>
        </xsl:for-each>
    </xsl:template>

    <!-- Abschnitt (Lebensphase) aus dem head des umgebenden listEvent -->
    <xsl:function name="mam:abschnitt" as="xs:string">
        <xsl:param name="event" as="node()"/>
        <xsl:value-of select="normalize-space($event/parent::tei:listEvent/tei:head[1])"/>
    </xsl:function>

    <!-- sortierbares ISO-Datum -->
    <xsl:function name="mam:sortdate" as="xs:string">
        <xsl:param name="event" as="node()"/>
        <xsl:value-of
            select="($event/@when, $event/@notBefore, $event/@from, $event/tei:desc[1]/tei:date[1]/(@when, @notBefore, @from))[1]"
        />
    </xsl:function>

    <!-- Inhalt -->
    <xsl:template match="tei:list">
        <ul class="list-unstyled mb-0">
            <xsl:apply-templates/>
        </ul>
    </xsl:template>
    <xsl:template match="tei:item">
        <li>
            <xsl:apply-templates/>
        </li>
    </xsl:template>
    <xsl:template match="tei:hi[@rend = 'italic']">
        <i>
            <xsl:apply-templates/>
        </i>
    </xsl:template>
    <xsl:template match="tei:rs[@ref]">
        <a href="{concat($pmb-base, replace(@ref, '^#?pmb', ''), '/')}" target="_blank"
            class="{concat('rs-', @type)}">
            <xsl:if test="@cert">
                <xsl:attribute name="title" select="concat('Zuordnung unsicher (', @cert, ')')"/>
            </xsl:if>
            <xsl:apply-templates/>
        </a>
        <xsl:if test="@cert = ('low', 'medium')">
            <sup>?</sup>
        </xsl:if>
    </xsl:template>
    <xsl:template match="tei:rs">
        <xsl:apply-templates/>
    </xsl:template>
</xsl:stylesheet>
